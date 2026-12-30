#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C

app=/opt/VidBee
tools=$app/resources/resources

rpm -V vidbee
test "$(command -v vidbee)" = /usr/bin/vidbee
test "$(readlink -f /usr/bin/vidbee)" = "$app/vidbee"
test "$(stat -c '%a:%U:%G' "$app/chrome-sandbox")" = 4755:root:root
test -s "$app/resources/app.asar"
test ! -e "$app/resources/package-type"
test -s /usr/share/icons/hicolor/512x512/apps/vidbee.png
grep -Fx 'MimeType=x-scheme-handler/vidbee;x-scheme-handler/com.vidbee;' \
    /usr/share/applications/vidbee.desktop

dependencies=$(ldd "$app/vidbee")
if grep -F 'not found' <<< "$dependencies"; then
    exit 1
fi

"$tools/yt-dlp_linux" --version
for tool in ffmpeg ffprobe; do
    test "$(readlink -f "$tools/ffmpeg/$tool")" = "/usr/bin/$tool"
    "$tools/ffmpeg/$tool" -version > /dev/null
done
"$tools/quickjs/qjs" -e 'if (1 + 1 !== 2) throw new Error("QuickJS smoke test failed")'

sample=$(mktemp --suffix=.wav)
trap 'rm -f -- "$sample"' EXIT
"$tools/ffmpeg/ffmpeg" -v error -y -f lavfi -i sine=frequency=440 -t 0.1 "$sample"
"$tools/ffmpeg/ffprobe" -v error -show_entries stream=codec_name "$sample" |
    grep -Fx 'codec_name=pcm_s16le'
