#!/usr/bin/env bash
# kdrive-update.sh — Infomaniak kDrive AppImage updater

set -euo pipefail

APPDIR="$HOME/Applications"
APPIMAGE="$APPDIR/kdrive.AppImage"
VERSION_FILE="$APPDIR/kdrive.version"
API_URL="https://www.infomaniak.com/drive/latest"
ARCH="linux-amd64"   # use linux-arm64 for ARM systems
TMPDIR_DL="$(mktemp -d)"
trap 'rm -rf "$TMPDIR_DL"' EXIT

# ── 1. Read currently installed version ───────────────────────────────────────
if [[ -f "$VERSION_FILE" ]]; then
    CURRENT_VERSION="$(cat "$VERSION_FILE")"
    echo "[INFO] Installed version: $CURRENT_VERSION"
else
    CURRENT_VERSION="0.0.0.0"
    echo "[INFO] No version file found – treating as fresh install."
fi

# ── 2. Query latest version from Infomaniak API ───────────────────────────────
echo "[INFO] Checking for updates..."
API_RESPONSE="$(curl -fsSL "$API_URL")"

LATEST_VERSION="$(echo "$API_RESPONSE" | jq -r ".\"$ARCH\".version")"
LATEST_URL="$(echo "$API_RESPONSE"     | jq -r ".\"$ARCH\".downloadurl")"

if [[ -z "$LATEST_VERSION" || "$LATEST_VERSION" == "null" ]]; then
    echo "[ERROR] Could not read version from API."
    exit 1
fi

echo "[INFO] Latest available version: $LATEST_VERSION"

# ── 3. Compare versions ───────────────────────────────────────────────────────
if [[ "$CURRENT_VERSION" == "$LATEST_VERSION" ]]; then
    echo "[OK] Already up to date. Nothing to do."
    exit 0
fi

NEWER="$(printf '%s\n%s' "$CURRENT_VERSION" "$LATEST_VERSION" | sort -V | tail -n1)"
if [[ "$NEWER" != "$LATEST_VERSION" ]]; then
    echo "[INFO] Installed version ($CURRENT_VERSION) is already newer. Aborting."
    exit 0
fi

# ── 4. Download new version ───────────────────────────────────────────────────
echo "[INFO] Downloading update $LATEST_VERSION..."
curl -L -# -o "$TMPDIR_DL/kdrive.AppImage" "$LATEST_URL"

# ── 5. Replace old version and update version file ───────────────────────────
mv "$TMPDIR_DL/kdrive.AppImage" "$APPIMAGE"
chmod +x "$APPIMAGE"
echo "$LATEST_VERSION" > "$VERSION_FILE"

echo "[OK] kDrive $LATEST_VERSION installed."

# ── 6. Restart kDrive ─────────────────────────────────────────────────────────
if pgrep -f "kdrive.AppImage" > /dev/null; then
    echo "[INFO] Stopping running kDrive instance..."
    pkill -f "kdrive.AppImage"
    sleep 2
fi

echo "[INFO] Starting kDrive..."
export DISPLAY="${DISPLAY:-:0}"
export WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-wayland-0}"
nohup "$APPIMAGE" > /dev/null 2>&1 &
echo "[OK] kDrive started."
