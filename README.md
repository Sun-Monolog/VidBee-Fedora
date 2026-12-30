# VidBee for Fedora

Fedora 45 x86_64 RPMs for the [VidBee desktop app](https://github.com/nexmoe/VidBee). Each RPM uses the Linux build published by VidBee upstream and retains its desktop launcher and URL handlers, along with the bundled yt-dlp and QuickJS tools.

## Install or upgrade

Download the RPM and its SHA-256 file from the [latest Fedora Release](https://github.com/Sun-Monolog/VidBee-Fedora/releases/latest). Open a terminal in your downloads directory and substitute the downloaded filename.

```sh
sha256sum --check vidbee-2.6.1-1.fc45.x86_64.rpm.sha256
sudo dnf install ./vidbee-2.6.1-1.fc45.x86_64.rpm
```

Use the same DNF command with the new RPM when upgrading. Start VidBee from the application menu or run `vidbee`.

VidBee uses the FFmpeg and ffprobe supplied by DNF. Codec availability follows your system’s FFmpeg package. Features that encode video with `libx264` require an FFmpeg build with that encoder.

## Release automation

GitHub Actions checks the latest official stable Release hourly at minute 27 UTC. It uses the same upstream tag and release notes, checks the SHA-256 digest of the Linux package, and builds and installs the RPM in Fedora 45 containers. The workflow publishes the RPM and its checksum together after verification.

Use **Actions → Fedora RPM → Run workflow** to sync immediately or backfill a stable tag with an upstream amd64 DEB and an asset digest. GitHub may disable scheduled workflows after 60 days of repository inactivity. You can re-enable the schedule from the Actions page. [GitHub Actions schedule documentation](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#schedule)

## Build locally

Use Fedora 45 x86_64 and an official amd64 DEB from the matching [VidBee Release](https://github.com/nexmoe/VidBee/releases).

```sh
sudo dnf install binutils desktop-file-utils redhat-rpm-config rpm-build tar xz zstd
./scripts/build-rpm.sh v2.6.1 /path/to/vidbee_2.6.1_amd64.deb
```

The RPM and its checksum are written to `dist/`.

## Upstream sources

The release notes link to the VidBee source Release. The bundle retains the upstream Electron and Chromium notices in `/opt/VidBee`. For bundled yt-dlp sources and license information, see the [yt-dlp release archive](https://github.com/yt-dlp/yt-dlp/releases) and [third-party notices](https://github.com/yt-dlp/yt-dlp/blob/master/THIRD_PARTY_LICENSES.txt).
