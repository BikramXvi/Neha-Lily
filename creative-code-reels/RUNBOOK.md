# Runbook

## The short version

**Double-click `run.bat`.**

It checks for Node.js (and installs it with winget if it is missing), installs every package the projects need, then starts the **love-words-flower** and opens it in your browser at http://localhost:5173.

Stop it with **Ctrl + C** in the window, or just close the window.

## Running a different project

Open a terminal in this folder and pass the project name:

| Command | What it runs | How it opens |
|---|---|---|
| `run.bat` | love-words-flower: the 3D rose made of "I love you" in 117 languages | Browser, http://localhost:5173 |
| `run.bat rose` | particle-rose-bouquet: 36 roses made of particles | Browser, http://localhost:5173 |
| `run.bat heart` | love-heart-td: birds that turn into a heart of words | Browser, http://localhost:5180 |
| `run.bat sakura` | code-sakura: the cherry-blossom tree | Opens the HTML file directly |
| `run.bat sakura-reel` | code-sakura reel layout (tree + typing code) | Browser, http://localhost:5181 |
| `run.bat krishna` | krishna-beats: renders the video with Python | Writes `krishna-beats\krishna_video.mp4`, then plays it |

Other options:

- `run.bat -SetupOnly` installs everything and starts nothing.
- `run.bat -Python` also installs Python and its packages: numpy, opencv-python, pillow, imageio-ffmpeg, scipy and playwright with Chromium. `krishna` does this on its own.

In PowerShell you can call `.\run.ps1` with the same arguments.

## What gets installed

| Item | Needed for | Installed by |
|---|---|---|
| Node.js 18+ (LTS) | flower, rose, heart, sakura-reel | winget, only if missing or older than 18 |
| npm packages (`node_modules`) | flower, rose | `npm install` in each folder, only the first time |
| `serve` | heart, sakura-reel | `npx` downloads it on first use |
| Python 3.12 + packages | krishna, and the heart MP4 export | Only with `-Python` or `krishna` |

The flower, heart and sakura projects load fonts or three.js from the internet, so stay online the first time you run them.

## Controls

- **love-words-flower:** the animation plays for about 30 seconds. Then you can drag to rotate, scroll to zoom, and press **R** to replay.
- **rose:** **R** restart · **Space** pause · **F** fullscreen · **E** export an MP4 (Shift+E for 60 fps).
- **heart:** **Space** pause · **R** restart · add `?t=10` to the URL to jump to 10 seconds.
- **sakura:** drag to rotate · scroll to zoom · **R** replay · **Space** pause.

## No install at all

Each of these runs with a double-click:

- `love-words-flower\love-flower-standalone.html`
- `particle-rose-bouquet\rose-bouquet-standalone.html`
- `code-sakura\code-sakura.html`

## Troubleshooting

| Problem | Fix |
|---|---|
| "Node.js was installed but is not on PATH yet" | Close the window, open a new one, and run `run.bat` again. |
| "winget is not available" | Install Node.js LTS from https://nodejs.org, then run again. |
| Port 5173 is already in use | Vite picks the next free port (5174, ...). Use the link it prints. |
| Packages seem broken | Delete the project's `node_modules` folder and run again. The script reinstalls it. |
| Black screen or very slow | Use Chrome or Edge with hardware acceleration on. For the rose, add `?q=0.5` to the URL. |
| heart page is blank when you double-click `index.html` | Use `run.bat heart` instead. It must be served, not opened as a file. |
| A PowerShell script error mentions execution policy | Use `run.bat`, which bypasses the policy for this one script. |
