# Twitch Recording Bot

A small Bash script that repeatedly checks a Twitch channel and records available streams with Streamlink. It then uses FFmpeg to encode the recording as H.265 video with MP3 audio. The current script is `src/recording-bot.sh`.

## Requirements

- Linux or another Unix-like system with Bash
- [Streamlink](https://streamlink.github.io/) available as `streamlink`
- [FFmpeg](https://ffmpeg.org/) available as `ffmpeg`, built with the `libx265` video encoder and `libmp3lame` audio encoder
- A Twitch OAuth token for authenticated Streamlink access

The recorder script's header also lists `youtube-dl`, although the current script commands do not invoke it.

On Debian or Ubuntu, install the tools with:

```sh
sudo apt update
sudo apt install bash ffmpeg streamlink
```

Check that FFmpeg includes the required encoders with `ffmpeg -encoders | grep -E 'libx265|libmp3lame'`.

## Configure and run

Edit the values near the top of `src/recording-bot.sh`:

- `STREAM_ADDRESS`: the Twitch channel URL to record.
- `TWITCH_TOKEN`: the value of the `auth-token` Twitch cookie (the script passes it to Streamlink as an OAuth token).
- `ROOT_DIR`: directory where raw and compressed recordings are written. Create this directory before starting the script.

Do not publish your OAuth token or commit it to Git. Keep it private and use a restricted local copy of the script if you need to store it on disk.

Run the recorder from the project root:

```sh
chmod +x src/recording-bot.sh
./src/recording-bot.sh
```

The script tries to record at `720p60`, falling back to `best`, then waits 60 seconds before retrying. It saves an intermediate `stream_<timestamp>.mp4` and a channel-named output file. The intermediate file is removed only after FFmpeg successfully compresses it.

## Install as an OpenRC service

`etc/init.d/twitch-recording-bot` is an OpenRC service wrapper. It is separate from the recorder script. 

From the project root:
```sh
chmod 755 etc/init.d/twitch-recording-bot
sudo cp etc/init.d/twitch-recording-bot /etc/init.d/
chmod +x src/recording-bot.sh
```

Edit `/etc/init.d/twitch-recording-bot` and replace the placeholder values: 

- `ENVIRONMENT` (the streamer's name), 
- `BASE_DIR` (the absolute path to the directory containing `recording-bot.sh`, such as `/path/to/twitch-record-bot/src`),
- `USER` (the account that should run the recorder). Ensure that this user can read the configured OAuth token and write
     to `ROOT_DIR`. 

The `depend()` function currently requires `net.venet0`; change that dependency if your OpenRC system uses a different 
network service.

Enable the service at boot and start it with OpenRC:

```sh
sudo rc-update add twitch-recording-bot default
sudo rc-service twitch-recording-bot start
```

Use `sudo rc-service twitch-recording-bot status` to check it, or `sudo rc-service twitch-recording-bot stop` to stop it.

## Change recording and output quality

In `src/recording-bot.sh`, the Streamlink quality argument is `'720p60,best'`. Change it to a Streamlink quality such as `'best'` or a specific available quality to select the source stream. The `best` fallback is used if `720p60` is unavailable.

FFmpeg output settings are on the `ffmpeg` command:

- Video: `-vcodec libx265 -crf 36`. Lower `-crf` values produce higher quality and larger files; higher values produce smaller files with more quality loss. Try a value around `28`–`32` as a starting point and compare the results.
- Audio: `-acodec libmp3lame -b:a 64K`. Increase `64K` (for example, to `128K`) for higher-bitrate audio and larger files. The chosen encoder must be supported by your FFmpeg build.

The Streamlink command also currently includes `--ffmpeg-video-transcode "h265"`, so video is transcoded by Streamlink and then encoded again by FFmpeg. To avoid this extra encoding step, remove that Streamlink option if you intend to use the FFmpeg compression settings below it.

## Convert existing videos

`src/convert.sh` batch-compresses the video files passed to it with H.265 video (`CRF 36`) and 64K MP3 audio. It requires Bash and FFmpeg built with `libx265` and `libmp3lame`.

Run it from the project root and provide one or more input files (or a shell-expanded wildcard):

```sh
bash src/convert.sh /path/to/video.mp4 /path/to/videos/*.mkv
```

Each output is written beside its input with `-compressed.mp4` appended to the filename. The script derives the output path by cutting the input path at its first period, so avoid periods anywhere in the input path (including directory names) to prevent unexpected output paths.
