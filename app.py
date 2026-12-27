#!/usr/bin/env python3
"""Paste-a-link video downloader page. Run: python app.py"""
import argparse
import json
import re
import shutil
import socket
import sys
import threading
import uuid
import webbrowser
from concurrent.futures import ThreadPoolExecutor
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import quote, urlsplit

from ytdl import build_opts, yt_dlp

SITES = ("youtube.com", "youtu.be", "facebook.com", "fb.watch", "instagram.com")
QUALITIES = {"best": None, "720": 720, "480": 480, "audio": None}
MAX_ITEMS = 10  # for links that hold several videos
ROOT = Path(__file__).resolve().parent
OUTPUT = ROOT / "downloads"

jobs = {}
pool = ThreadPoolExecutor(max_workers=1)  # one at a time; the rest wait
cookies_browser = None
allowed_hosts = set()


def clean_url(text):
    """Return the first supported link in text, or None."""
    match = re.search(r"https?://\S+", text)
    url = match.group() if match else "https://" + text.strip()
    try:
        host = (urlsplit(url).hostname or "").lower()
    except ValueError:
        return None
    if re.search(r"\s", url):
        return None
    return url if any(host == s or host.endswith("." + s) for s in SITES) else None


def friendly_error(exc):
    msg = re.sub(r"\x1b\[[0-9;]*m", "", str(exc)).removeprefix("ERROR: ")
    low = msg.lower()
    if any(w in low for w in ("log in", "login", "sign in", "cookies", "private")):
        return ("This post is private or the site wants a login. Restart with: "
                "python app.py --cookies-from-browser chrome")
    if "ffmpeg" in low:
        return "ffmpeg is missing. Install it, then try again."
    return msg[:300]


def run_job(job, url, quality):
    def progress(d):
        total = d.get("total_bytes") or d.get("total_bytes_estimate")
        if d["status"] == "downloading" and total:
            job["percent"] = min(100, int(d.get("downloaded_bytes", 0) * 100 / total))
        elif d["status"] == "finished":
            job["status"] = "processing"
            return
        job["status"] = "downloading"

    audio = quality == "audio"
    opts = build_opts(argparse.Namespace(
        output=str(OUTPUT), audio=audio, quality=QUALITIES[quality],
        playlist=False, subs=False, cookies_from_browser=cookies_browser))
    size = "" if audio else "%(height& {}p|)s"
    opts.update({
        # Quality is in the name so 480p and 720p copies don't collide.
        "outtmpl": f"{OUTPUT}/%(title).120B [%(id)s{size}].%(ext)s",
        "ignoreerrors": False,
        "playlistend": MAX_ITEMS,
        "progress_hooks": [progress],
        "noprogress": True,
        # H.264/AAC plays on every phone and computer.
        "format_sort": ["vcodec:h264", "acodec:aac"],
    })
    job["status"] = "downloading"
    try:
        with yt_dlp.YoutubeDL(opts) as ydl:
            info = ydl.extract_info(url)
        entries = info.get("entries") or [info]
        job["files"] = [Path(d["filepath"]) for e in entries if e
                        for d in e.get("requested_downloads", [])]
        if not job["files"]:
            raise RuntimeError("No video found at that link.")
        job["status"] = "done"
    except Exception as exc:  # shown to the user on the page
        job["error"] = friendly_error(exc)
        job["status"] = "error"


class Handler(BaseHTTPRequestHandler):
    def reply(self, code, body, ctype="application/json"):
        data = body if isinstance(body, bytes) else json.dumps(body).encode()
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def host_ok(self):
        # Stops other websites from reaching this server through DNS tricks.
        if self.headers.get("Host", "") in allowed_hosts:
            return True
        self.reply(403, {"error": "Unknown host"})
        return False

    def do_GET(self):
        if not self.host_ok():
            return
        parts = self.path.split("?")[0].strip("/").split("/")
        if parts == [""]:
            return self.reply(200, (ROOT / "index.html").read_bytes(),
                              "text/html; charset=utf-8")
        job = jobs.get(parts[1]) if len(parts) > 1 else None
        if job and parts[0] == "job" and len(parts) == 2:
            return self.reply(200, {**job, "files": [f.name for f in job["files"]]})
        if job and parts[0] == "file" and len(parts) == 3 and parts[2].isdecimal():
            index = int(parts[2])
            if index < len(job["files"]) and job["files"][index].is_file():
                return self.send_file(job["files"][index])
        self.reply(404, {"error": "Not found"})

    def send_file(self, path):
        self.send_response(200)
        self.send_header("Content-Type", "application/octet-stream")
        self.send_header("Content-Length", str(path.stat().st_size))
        self.send_header("Content-Disposition",
                         f"attachment; filename*=UTF-8''{quote(path.name, safe='')}")
        self.end_headers()
        try:
            with path.open("rb") as fh:
                shutil.copyfileobj(fh, self.wfile)
        except (BrokenPipeError, ConnectionResetError):
            pass  # the browser cancelled

    def do_POST(self):
        if not self.host_ok():
            return
        # Requiring JSON stops other websites from submitting a form here.
        if self.path != "/download" or self.headers.get("Content-Type") != "application/json":
            return self.reply(404, {"error": "Not found"})
        try:
            length = int(self.headers.get("Content-Length", 0))
            if not 0 < length <= 10_000:
                raise ValueError
            body = json.loads(self.rfile.read(length))
            url, quality = clean_url(body["url"]), body.get("quality", "best")
            if quality not in QUALITIES:
                raise ValueError
        except (ValueError, KeyError, TypeError):
            return self.reply(400, {"error": "Bad request"})
        if not url:
            return self.reply(400, {
                "error": "Paste a YouTube, Facebook or Instagram link."})
        job_id = uuid.uuid4().hex
        jobs[job_id] = {"status": "waiting", "percent": 0, "files": [], "error": None}
        pool.submit(run_job, jobs[job_id], url, quality)
        self.reply(200, {"id": job_id})

    def log_message(self, *args):
        pass


def lan_ip():
    with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:
        s.connect(("192.0.2.1", 80))  # sends nothing; just picks the network
        return s.getsockname()[0]


def main():
    global cookies_browser
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--port", type=int, default=8000)
    p.add_argument("--lan", action="store_true", help="allow phones on the same Wi-Fi")
    p.add_argument("--no-open", action="store_true", help="don't open the browser")
    p.add_argument("--cookies-from-browser", metavar="BROWSER",
                   help="use your login from chrome, firefox, edge, safari...")
    args = p.parse_args()
    cookies_browser = args.cookies_from_browser
    if not shutil.which("ffmpeg"):
        print("Warning: ffmpeg not found. Most downloads need it.", file=sys.stderr)
    if not (shutil.which("deno") or shutil.which("node")):
        print("Warning: Deno or Node.js not found. YouTube may fail.", file=sys.stderr)

    allowed_hosts.update({f"localhost:{args.port}", f"127.0.0.1:{args.port}"})
    server = ThreadingHTTPServer(("0.0.0.0" if args.lan else "127.0.0.1", args.port), Handler)
    url = f"http://localhost:{args.port}"
    print(f"Open {url}  (Ctrl+C to stop)")
    if args.lan:
        ip = lan_ip()
        allowed_hosts.add(f"{ip}:{args.port}")
        print(f"On your phone: http://{ip}:{args.port}")
    if not args.no_open:
        threading.Timer(0.5, webbrowser.open, [url]).start()
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pool.shutdown(wait=False, cancel_futures=True)


if __name__ == "__main__":
    main()
