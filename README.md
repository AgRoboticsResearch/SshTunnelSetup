# SshTunnelSetup

Scripts and systemd service for maintaining a persistent SSH reverse tunnel from a Jetson device to a remote server.

## Architecture

```
Jetson (localhost:22) ──SSH reverse tunnel──► barl.space:2026
```

Connect to the Jetson from barl.space:

```bash
ssh -p 2026 brl@localhost
```

## Setup

### 1. Add SSH key to barl.space

On barl.space, add the Jetson's public key:

```bash
echo "ssh-ed25519 <PUBLIC_KEY> jetson@brl-orin-nx" >> ~/.ssh/authorized_keys
```

### 2. Run the setup script on Jetson

```bash
./setup-tunnel.sh
```

This installs the systemd service, tests SSH connectivity, enables auto-start, and starts the tunnel.

## Files

| File | Description |
|------|-------------|
| `setup-tunnel.sh` | One-shot setup script (install, test, enable, start) |
| `check-tunnel.sh` | Health check script (service status, port listening, logs) |
| `ssh-reverse-tunnel.service` | Systemd unit file for the persistent tunnel |

## Reliability Features

- Auto-starts on boot via systemd
- Auto-restarts within 5 seconds on failure
- Keep-alive heartbeat every 30 seconds
- Detects dead connections and reconnects (3 missed heartbeats)
- Waits for network to be online before starting

## Monitoring

```bash
# Quick health check
./check-tunnel.sh

# Live logs
journalctl -u ssh-tunnel -f

# Service status
sudo systemctl status ssh-reverse-tunnel.service
```

## Configuration

| Setting | Value |
|---------|-------|
| Service name | `ssh-reverse-tunnel.service` |
| Remote port | 2026 |
| Remote user | `shenmu@barl.space` |
| Local user | `brl` |
| Keep-alive interval | 30s |
| Restart delay | 5s |
