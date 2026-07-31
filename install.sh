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
mkdir -p ~/.local/bin/
cp scripts/wayland-spice-clipboard ~/.local/bin/
chmod +x ~/.local/bin/wayland-spice-clipboard

echo "Setting up service..."
mkdir -p ~/.config/systemd/user
cp systemd/wayland-spice-clipboard.service ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user enable --now wayland-spice-clipboard.service

echo "Installing sync command..."
cp scripts/syncclip ~/.local/bin/
chmod +x ~/.local/bin/syncclip

#echo "Setting up spice agent..."
#./scripts/setup-spice-autostart.sh

sudo systemctl enable --now spice-vdagentd

echo "Installation complete!"
echo "Check status: systemctl --user status wayland-spice-clipboard.service"
echo "Monitor logs: journalctl --user -u wayland-spice-clipboard.service -f"
echo "Trigger sync: syncclip"
