cat << 'END_SCRIPT' > ~/solomonlaunch.sh
#!/usr/bin/env bash
set -euo pipefail

DRIVE_ROOT="/mnt/chromeos/shared/removable/WHITEOUT"
SOLOMON_DIR="$DRIVE_ROOT/SolomonDigital"
ARCHIVE_TAR="$HOME/Solomon-Digital-Installer-linux-x64.tar.gz"
INSTALLER_DIR="$HOME/solomon-installer"

sudo apt-get update
sudo apt-get upgrade -y

sudo apt-get install -y \
  libfuse2 libnss3 libnspr4 libatk1.0-0 libatk-bridge2.0-0 \
  libcups2 libdrm2 libxkbcommon0 libxcomposite1 libxdamage1 \
  libxfixes3 libxrandr2 libgbm1 || true
sudo apt-get install -y libasound2t64 || sudo apt-get install -y libasound2 || true

if [ ! -d "$SOLOMON_DIR" ]; then
  if [ -f "$ARCHIVE_TAR" ]; then
    mkdir -p "$INSTALLER_DIR"
    tar -xzvf "$ARCHIVE_TAR" -C "$INSTALLER_DIR"
    echo "Extracted installer to $INSTALLER_DIR."
    echo "Run: cd \"$INSTALLER_DIR\" && ./\"Solomon Digital Installer\""
    echo "Select $DRIVE_ROOT when prompted, download the launcher + core files, then re-run this script."
    exit 0
  else
    echo "ERROR: $SOLOMON_DIR not found and $ARCHIVE_TAR not found in $HOME."
    echo "Share WHITEOUT with Linux in Files, or move Solomon-Digital-Installer-linux-x64.tar.gz into Linux files first."
    exit 1
  fi
fi

APPIMAGE_SRC=""
if [ -f "$SOLOMON_DIR/Start Solomon - Linux Launcher/Start Solomon - Linux (x64).AppImage" ]; then
  APPIMAGE_SRC="$SOLOMON_DIR/Start Solomon - Linux Launcher/Start Solomon - Linux (x64).AppImage"
elif [ -f "$SOLOMON_DIR/start.AppImage" ]; then
  APPIMAGE_SRC="$SOLOMON_DIR/start.AppImage"
else
  echo "ERROR: Could not find Start Solomon - Linux (x64).AppImage or start.AppImage inside $SOLOMON_DIR."
  exit 1
fi

cp -f "$APPIMAGE_SRC" "$HOME/start.AppImage"
chmod +x "$HOME/start.AppImage"

sudo mkdir -p "/media/$USER" "/run/media/$USER"
sudo ln -sfn "$DRIVE_ROOT" "/media/$USER/WHITEOUT"
sudo ln -sfn "$DRIVE_ROOT" "/run/media/$USER/WHITEOUT"
sudo ln -sfn "$SOLOMON_DIR" "/media/$USER/SolomonDigital"
sudo ln -sfn "$SOLOMON_DIR" "/run/media/$USER/SolomonDigital"

if [ -e "$HOME/.solomon" ] && [ ! -L "$HOME/.solomon" ]; then
  mv "$HOME/.solomon" "$HOME/.solomon.bak.$(date +%s)"
fi
[ -d "$SOLOMON_DIR/.solomon" ] && ln -sfn "$SOLOMON_DIR/.solomon" "$HOME/.solomon"

if [ -d "$SOLOMON_DIR/Personal Files" ]; then
  if [ -e "$HOME/Personal Files" ] && [ ! -L "$HOME/Personal Files" ]; then
    mv "$HOME/Personal Files" "$HOME/Personal Files.bak.$(date +%s)"
  fi
  ln -sfn "$SOLOMON_DIR/Personal Files" "$HOME/Personal Files"
fi

if [ -L "$HOME/.assets" ]; then
  rm -f "$HOME/.assets"
elif [ -d "$HOME/.assets" ]; then
  mv "$HOME/.assets" "$HOME/.assets.bak.$(date +%s)"
fi
mkdir -p "$HOME/.assets"

if [ -d "$SOLOMON_DIR/.assets/bin" ]; then
  cp -rf "$SOLOMON_DIR/.assets/bin" "$HOME/.assets/bin"
  chmod +x "$HOME/.assets/bin/"* 2>/dev/null || true
fi

if [ -d "$SOLOMON_DIR/.assets" ]; then
  for item in "$SOLOMON_DIR/.assets/"*; do
    [ -e "$item" ] || continue
    name="$(basename "$item")"
    [ "$name" = "bin" ] && continue
    ln -sfn "$item" "$HOME/.assets/$name"
  done
fi

if [ -L "$HOME/EBooks" ]; then
  rm -f "$HOME/EBooks"
elif [ -d "$HOME/EBooks" ]; then
  mv "$HOME/EBooks" "$HOME/EBooks.bak.$(date +%s)"
fi
mkdir -p "$HOME/EBooks"

if [ -d "$SOLOMON_DIR/EBooks" ]; then
  for item in "$SOLOMON_DIR/EBooks/"*; do
    [ -e "$item" ] || continue
    ln -sfn "$item" "$HOME/EBooks/$(basename "$item")"
  done
fi

mkdir -p "$HOME/.local/share/icons" "$HOME/.local/share/applications"
rm -rf "$HOME/squashfs-root"
(
  cd "$HOME"
  "$HOME/start.AppImage" --appimage-extract "usr/share/icons/hicolor/512x512/apps/solomon-drive-interface-electron.png" >/dev/null
)
ICON_SRC="$HOME/squashfs-root/usr/share/icons/hicolor/512x512/apps/solomon-drive-interface-electron.png"
ICON_DST="$HOME/.local/share/icons/solomon-digital.png"
if [ -f "$ICON_SRC" ]; then
  cp -f "$ICON_SRC" "$ICON_DST"
else
  ICON_DST="$SOLOMON_DIR/.assets/icons/solomon-drive-interface-electron.png"
fi
rm -rf "$HOME/squashfs-root"

cat <<EOF > "$HOME/.local/share/applications/solomon-digital.desktop"
[Desktop Entry]
Type=Application
Name=Solomon Digital
Comment=Offline survival library and E-Books
Exec=$HOME/start.AppImage
Icon=$ICON_DST
Path=$HOME
Terminal=false
Categories=Utility;Education;
EOF

chmod +x "$HOME/.local/share/applications/solomon-digital.desktop"
update-desktop-database "$HOME/.local/share/applications/" 2>/dev/null || true

echo "Setup complete. Open ChromeOS Launcher > Linux apps > Solomon Digital."
END_SCRIPT
chmod +x ~/solomonlaunch.sh
./solomonlaunch.sh
