cat << 'EOF' > ~/run-solomon-installer.sh
#!/usr/bin/env bash
set -euo pipefail

ARCHIVE="$HOME/Solomon-Digital-Installer-linux-x64.tar.gz"
DEST="$HOME/solomon-installer"

ls -lh "$ARCHIVE"
mkdir -p "$DEST"
tar -xzvf "$ARCHIVE" -C "$DEST"

cd "$DEST"
if [ -f "./Solomon Digital Installer" ]; then
  chmod +x "./Solomon Digital Installer"
  ./"Solomon Digital Installer"
else
  ls -la "$DEST"
  echo "Check the extracted filename above and run it with chmod +x."
fi
EOF
chmod +x ~/run-solomon-installer.sh && ~/run-solomon-installer.sh