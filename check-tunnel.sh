#!/bin/bash
# SSH Tunnel Health Check Script

echo "=== SSH Tunnel Status ==="
echo

# Check if service is running
if systemctl is-active --quiet ssh-reverse-tunnel.service; then
    echo "✓ Service is running"
else
    echo "✗ Service is NOT running"
    exit 1
fi

# Check if tunnel port is listening
if ss -tn | grep -q ':2022'; then
    echo "✓ Tunnel port 2022 is listening"
else
    echo "✗ Tunnel port 2022 is NOT listening"
fi

# Show recent logs
echo
echo "=== Recent logs (last 10 entries) ==="
journalctl -u ssh-tunnel -n 10 --no-pager

# Show service status
echo
echo "=== Service Status ==="
systemctl status ssh-reverse-tunnel.service --no-pager
