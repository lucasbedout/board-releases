# Board

Releases of Board, a Mac app that gives each coding-agent session one structured screen. Apple Silicon Macs only.

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/lucasbedout/board-releases/main/install.sh | sh
```

This downloads the latest release, checks its checksum, puts Board in `/Applications` and opens it. After that, Board updates itself.

## Or download the disk image

Download `Board.dmg` from the [latest release](https://github.com/lucasbedout/board-releases/releases/latest). The app is not notarised yet, so macOS refuses to open the image: click Done, open System Settings, Privacy & Security, and click Open Anyway.
