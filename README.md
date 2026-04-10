# kdrive-update.sh

A bash script to automatically update the [Infomaniak kDrive](https://www.infomaniak.com/en/apps/kdrive) desktop client AppImage on Linux.

## How it works

The script queries Infomaniak's official update API (`https://www.infomaniak.com/drive/latest`) to check the latest available version, compares it to the currently installed version stored in a sidecar file, and downloads and replaces the AppImage if an update is available. If kDrive is running, it is stopped before the update and restarted afterwards.

## Requirements

- `bash` ≥ 4
- `curl`
- `jq`

On Ubuntu/Debian: `sudo apt install curl jq`

## Installation

1. Place `kdrive-update.sh` in `~/.local/bin/`:

```bash
mkdir -p ~/.local/bin
mv kdrive-update.sh ~/.local/bin/
chmod +x ~/.local/bin/kdrive-update.sh
```

2. Create the directory where the AppImage will live and make sure it exists before running the script for the first time. The default is `~/Applications/` — if you'd prefer a different location, that's totally fine, just update the `APPDIR` variable at the top of the script accordingly:

```bash
mkdir -p ~/Applications
```

## Usage

```bash
kdrive-update.sh
```

On first run, no version file is needed — the script treats any missing version file as a fresh install and downloads the latest version. After a successful update, a `kdrive.version` sidecar file is created next to the AppImage to track the installed version.

```
~/Applications/
├── kdrive.AppImage
└── kdrive.version
```

## Configuration

At the top of the script, two variables can be adjusted:

| Variable | Default | Description |
|----------|---------|-------------|
| `APPDIR` | `$HOME/Applications` | Directory where the AppImage is stored |
| `ARCH` | `linux-amd64` | Architecture — use `linux-arm64` for ARM systems |

## Notes

- **Display environment**: The script sets both `DISPLAY` and `WAYLAND_DISPLAY` automatically, so it works on both X11 and Wayland without any manual configuration.
- **No checksum verification**: Infomaniak does not publish checksums for their AppImage releases. The download is protected by HTTPS.
- **The AppImage filename stays fixed** (`kdrive.AppImage`) — the version is tracked separately in `kdrive.version`, so any `.desktop` entries or autostart configurations pointing to the AppImage do not need to be updated after an upgrade.

## License

MIT
