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
"$tools/ffmpeg/ffmpeg" -version > /dev/null
"$tools/ffmpeg/ffprobe" -version > /dev/null
"$tools/quickjs/qjs" -e 'if (1 + 1 !== 2) throw new Error("QuickJS smoke test failed")'
