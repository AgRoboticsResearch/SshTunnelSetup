# SSH Reverse Tunnel Setup - Maximum Reliability

## Overview
This setup provides an auto-starting, self-healing SSH reverse tunnel from your Jetson to barl.space on **port 2026**.

## What's Been Created

1. **SSH Keys**: Generated at ~/.ssh/id_ed25519
2. **Systemd Service**: /home/brl/ssh-reverse-tunnel.service
3. **Setup Script**: /home/brl/setup-tunnel.sh
4. **Health Check**: /home/brl/check-tunnel.sh

## Installation Steps

### Step 1: Add SSH Key to barl.space

Run this on barl.space:
```bash
echo "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICoX5EEpUUmbBokwA2nAJwHO1jjyzd57iOsQ05daiXgN jetson@brl-orin-nx" >> ~/.ssh/authorized_keys
```

### Step 2: Run Setup Script on Jetson

```bash
cd ~
./setup-tunnel.sh
```

This will:
- Install the systemd service
- Test SSH key authentication
- Enable auto-start on boot
- Start the tunnel service

## Maximum Reliability Features

✓ **Auto-start on boot**: Service starts automatically
✓ **Auto-restart on failure**: Restarts within 5 seconds if it fails
✓ **Keep-alive monitoring**: Sends keep-alive every 30 seconds
✓ **Connection failure detection**: Exits after 3 failed keep-alives
✓ **Network wait**: Waits for network to be ready before starting
✓ **Resource management**: Proper file descriptor limits
✓ **Comprehensive logging**: All activity logged to journal

## Monitoring Commands

### Check tunnel status:
```bash
./check-tunnel.sh
```

### View live logs:
```bash
journalctl -u ssh-tunnel -f
```

### Restart service manually:
```bash
sudo systemctl restart ssh-reverse-tunnel.service
```

### Check if tunnel is working (from barl.space):
```bash
ssh -p 2026 brl@localhost "hostname"
```

## Service Configuration

- **Service Name**: ssh-reverse-tunnel.service
- **Tunnel**: localhost:22 (Jetson) → barl.space:2026
- **User**: brl
- **Restart**: Always, with 5 second delay
- **Keep-alive**: 30 seconds

## Troubleshooting

### Service won't start:
```bash
journalctl -u ssh-tunnel -n 50
```

### SSH key authentication fails:
```bash
ssh -v shenmu@barl.space
```

### Tunnel not working:
1. Check firewall on barl.space allows port 2026
2. Verify SSH key is in authorized_keys on barl.space
3. Check network connectivity: `ping barl.space`

### Host key conflict on barl.space:
If you see "REMOTE HOST IDENTIFICATION HAS CHANGED" when testing, clean the old entry:
```bash
ssh-keygen -f ~/.ssh/known_hosts -R "[127.0.0.1]:2022"
ssh-keygen -f ~/.ssh/known_hosts -R "[127.0.0.1]:2026"
```
