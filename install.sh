#!/bin/bash
set -e

echo "Installing Wayland SPICE clipboard fix..."

if [ "$XDG_SESSION_TYPE" != "wayland" ]; then
    echo "Warning: Not running on Wayland session"
    read -p "Continue? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

echo "Installing dependencies..."
sudo dnf install -y wl-clipboard xclip spice-vdagent

echo "Installing bridge script..."
sudo cp scripts/wayland-spice-clipboard /usr/local/bin/
sudo chmod +x /usr/local/bin/wayland-spice-clipboard

echo "Installing on-demand sync helper..."
sudo cp scripts/spice-clipboard-once /usr/local/bin/
sudo chmod +x /usr/local/bin/spice-clipboard-once

echo "Disabling continuous polling service (if present)..."
systemctl --user disable wayland-spice-clipboard.service 2>/dev/null || true
systemctl --user stop wayland-spice-clipboard.service 2>/dev/null || true
rm -f ~/.config/systemd/user/wayland-spice-clipboard.service
systemctl --user daemon-reload 2>/dev/null || true

echo "Setting up spice agent..."
./scripts/setup-spice-autostart.sh

sudo systemctl enable spice-vdagentd
sudo systemctl start spice-vdagentd

echo "Installation complete!"
echo "Bind a keyboard shortcut to sync the clipboard on demand:"
echo "  /usr/local/bin/spice-clipboard-once sync"
echo "Pull from host on demand:"
echo "  /usr/local/bin/spice-clipboard-once sync-back"
