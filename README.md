# Video link downloader

Paste a YouTube, Facebook or Instagram link and save the video (MP4) or just the audio (MP3).

## Set up (once)

1. Install [Python](https://www.python.org/downloads/) 3.10 or newer, [ffmpeg](https://ffmpeg.org/download.html), and [Deno](https://deno.com/) or [Node.js](https://nodejs.org/) (needed for YouTube).
2. In this folder, run `pip install -U -r requirements.txt`

## Use

    python app.py

Your browser opens the page. Paste a link and press Download. Files are also kept in the `downloads` folder.

- **From your phone:** run `python app.py --lan` and open the address it prints, on the same Wi-Fi. Anyone on that Wi-Fi can use the page while it runs, so only do this at home.
- **Post needs a login** (common on Instagram): run `python app.py --cookies-from-browser chrome` (or firefox, edge, safari). It uses the login already in that browser. Avoid combining this with `--lan`: others on the Wi-Fi could then download what your account can see.
- **A site suddenly stops working:** the sites change often. Run `pip install -U -r requirements.txt` again.

Prefer the terminal? See `python ytdl.py --help`.

Only download videos you own or have permission to save. The sites' terms may restrict downloading.
