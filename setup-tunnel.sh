#!/bin/bash
set -e

echo "=== SSH Reverse Tunnel Setup Script (Port 2026) ==="
echo

# Step 1: Install service file
echo "[1/4] Installing systemd service file..."
sudo cp /home/brl/ssh-reverse-tunnel.service /etc/systemd/system/
sudo chmod 644 /etc/systemd/system/ssh-reverse-tunnel.service

# Step 2: Test SSH connection
echo
echo "[2/4] Testing SSH connection to barl.space..."
if ssh -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=no shenmu@barl.space "echo 'Connection successful'" 2>&1 | grep -q 'Connection successful'; then
    echo "✓ SSH key authentication works!"
else
    echo "✗ SSH key authentication FAILED"
    echo "Please add this public key to barl.space:~/.ssh/authorized_keys"
    cat ~/.ssh/id_ed25519.pub
    echo
    read -p "Press Enter after adding the key to continue..."
fi

# Step 3: Reload systemd and enable service
echo
echo "[3/4] Reloading systemd and enabling service..."
sudo systemctl daemon-reload
sudo systemctl enable ssh-reverse-tunnel.service

# Step 4: Start the service
echo
echo "[4/4] Starting the service..."
sudo systemctl start ssh-reverse-tunnel.service

echo
echo "=== Setup Complete ==="
echo "Checking service status:"
sudo systemctl status ssh-reverse-tunnel.service --no-pager
echo
echo "To connect from barl.space: ssh -p 2026 brl@localhost"
echo "To view logs: journalctl -u ssh-tunnel -f"
