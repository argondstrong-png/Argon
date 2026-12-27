#!/usr/bin/env python3
"""YouTube / Facebook / Instagram link downloader built on yt-dlp.

Prefer a page where you paste a link? Run: python app.py

Use only for content you have the right to download (your own videos,
Creative Commons / public domain, or where the uploader allows it).

Examples:
  python ytdl.py https://youtu.be/XXXX                 # best video+audio (mp4)
  python ytdl.py -a https://youtu.be/XXXX              # audio only (mp3)
  python ytdl.py -q 720 URL1 URL2                      # cap at 720p
  python ytdl.py -f links.txt -o downloads             # batch from a file
  python ytdl.py --subs URL                            # also grab subtitles
  python ytdl.py --cookies-from-browser chrome URL     # posts that need a login
"""
import argparse
import sys

try:
    import yt_dlp
except ImportError:
    sys.exit("yt-dlp is not installed. Run: pip install -U -r requirements.txt")


def build_opts(args):
    opts = {
        "outtmpl": f"{args.output}/%(title)s [%(id)s].%(ext)s",
        "noplaylist": not args.playlist,
        "restrictfilenames": False,
        "continuedl": True,
        "ignoreerrors": True,
        "retries": 5,
        # YouTube needs a JavaScript runtime; use whichever is installed.
        "js_runtimes": {"deno": {}, "node": {}},
    }
    if args.cookies_from_browser:
        opts["cookiesfrombrowser"] = (args.cookies_from_browser,)
    if args.audio:
        opts["format"] = "bestaudio/best"
        opts["postprocessors"] = [{
            "key": "FFmpegExtractAudio",
            "preferredcodec": "mp3",
            "preferredquality": "192",
        }]
    else:
        height = f"[height<={args.quality}]" if args.quality else ""
        opts["format"] = f"bestvideo{height}+bestaudio/best{height}"
        opts["merge_output_format"] = "mp4"
    if args.subs:
        opts.update({"writesubtitles": True, "writeautomaticsub": True,
                     "subtitleslangs": ["en"]})
    return opts


def main():
    p = argparse.ArgumentParser(description="Download YouTube, Facebook and Instagram links")
    p.add_argument("urls", nargs="*", help="video/playlist URLs")
    p.add_argument("-f", "--file", help="text file with one URL per line")
    p.add_argument("-o", "--output", default="downloads", help="output folder")
    p.add_argument("-a", "--audio", action="store_true", help="audio only (mp3)")
    p.add_argument("-q", "--quality", type=int, help="max video height, e.g. 720")
    p.add_argument("--playlist", action="store_true", help="download whole playlists")
    p.add_argument("--subs", action="store_true", help="download English subtitles")
    p.add_argument("--cookies-from-browser", metavar="BROWSER",
                   help="use your login from chrome, firefox, edge, safari...")
    args = p.parse_args()

    urls = list(args.urls)
    if args.file:
        with open(args.file) as fh:
            urls += [l.strip() for l in fh if l.strip() and not l.startswith("#")]
    if not urls:
        p.error("give at least one URL or --file")

    with yt_dlp.YoutubeDL(build_opts(args)) as ydl:
        code = ydl.download(urls)
    sys.exit(1 if code else 0)


if __name__ == "__main__":
    main()
