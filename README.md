# Long to Shorts — AI Video Clipper for Claude Code

Turn one long video into captioned YouTube Shorts, Instagram Reels or TikToks. Claude reads the transcript and shows you a shortlist of clips with timestamps. Approve the ones you want, and it renders them together as vertical MP4s.

I used it to [turn a four-minute video into three Shorts](https://ansubkhan.com/blogs/long-to-shorts). It kept my screen recording on top and moved my face below it.

## Install

Run this in your project folder with Node.js installed.

```sh
npx skills add Ansub/long-to-shorts -a claude-code
```

Start a new Claude Code session in that folder. Replace the example path with a video on your computer.

```text
/long-to-shorts turn ~/Movies/my-video.mp4 into shorts
```

The skill is free and open source. Claude Code access is separate. First use sets up a private Python environment and downloads a roughly 3 GB Whisper model unless one is already available. The editor needs FFmpeg, Python and whisper.cpp.

Setup checks for missing system tools first. You can install them yourself or approve the optional installer (`bash setup.sh --install-tools` on macOS/Linux or `.\setup.ps1 -InstallTools` on Windows).

### Install from inside Claude Code

If you prefer to skip the terminal, paste this into Claude Code.

```text
Install the long-to-shorts skill for me from https://github.com/Ansub/long-to-shorts.
Clone it into ~/.claude/skills/long-to-shorts, read its README.md and SKILL.md, run the setup
for my computer, check it works, and tell me how to use it.
```

## What you get

- **Clips you choose.** Review the timestamps and first lines before rendering. Ask for a specific number or let Claude suggest moments that make sense on their own.
- **Vertical framing.** Talking-head shots get a 9:16 crop. For tutorials, the screen and presenter can share the frame.
- **Word-by-word captions.** The caption position changes with the layout. You can add a local music file or leave the original audio alone.
- **A folder of finished clips.** Each MP4 is 1080×1920 at the source frame rate. You also get titles in `titles.md` and three frames from each Short in `review.jpg`.

## What works best

Use a local recording of a podcast, webinar, tutorial or interview. A 4K source gives the vertical crop more detail. Video processing runs on macOS, Windows or Linux. Claude Code still connects to Anthropic and can use transcripts and preview frames as context.

Editing one raw vertical phone clip? [Claude Shorts](https://github.com/Ansub/claude-shorts) cuts retakes and turns it into a single Short.

Made by [Ansub Khan](https://ansubkhan.com/about). [MIT licensed](LICENSE).
