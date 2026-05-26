# SSH Reverse Tunnel Workflow

## Overview
Setup a persistent, auto-restarting SSH reverse tunnel from Jetson (brl@192.168.3.66) to barl.space (shenmu@barl.space) on port 2026.

## Quick Start

### On barl.space:

```bash
# Add Jetson's SSH public key
echo "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICoX5EEpUUmbBokwA2nAJwHO1jjyzd57iOsQ05daiXgN jetson@brl-orin-nx" >> ~/.ssh/authorized_keys

# Clean old host key entries (if any)
ssh-keygen -f ~/.ssh/known_hosts -R "[127.0.0.1]:2022"
ssh-keygen -f ~/.ssh/known_hosts -R "[127.0.0.1]:2026"
```

### On Jetson:

```bash
# Run setup script
cd ~
./setup-tunnel.sh
```

### Test from barl.space:

```bash
ssh -p 2026 brl@localhost "hostname"
```

---

## Manual Setup (If Setup Script Fails)

### Step 1: Install Service File

```bash
sudo cp /home/brl/ssh-reverse-tunnel.service /etc/systemd/system/
sudo chmod 644 /etc/systemd/system/ssh-reverse-tunnel.service
```

### Step 2: Reload Systemd

```bash
sudo systemctl daemon-reload
```

### Step 3: Enable Auto-Start on Boot

```bash
sudo systemctl enable ssh-reverse-tunnel.service
```

### Step 4: Start the Service

```bash
sudo systemctl start ssh-reverse-tunnel.service
```

### Step 5: Verify Service Status

```bash
sudo systemctl status ssh-reverse-tunnel.service
```

### Step 6: Verify Port is Correct (2026)

```bash
ps aux | grep ssh | grep 2026
```

Expected output should show:
`/usr/bin/ssh ... -R 2026:localhost:22 shenmu@barl.space`

---

## Updating the Service (When Port Changed)

If you need to update the service configuration (e.g., change port):

```bash
# Stop the service
sudo systemctl stop ssh-reverse-tunnel.service

# Copy updated service file
sudo cp /home/brl/ssh-reverse-tunnel.service /etc/systemd/system/

# Set permissions
sudo chmod 644 /etc/systemd/system/ssh-reverse-tunnel.service

# Reload systemd
sudo systemctl daemon-reload

# Restart service
sudo systemctl start ssh-reverse-tunnel.service

# Verify status
sudo systemctl status ssh-reverse-tunnel.service
```

**All in one command:**
```bash
sudo systemctl stop ssh-reverse-tunnel.service && sudo cp /home/brl/ssh-reverse-tunnel.service /etc/systemd/system/ && sudo chmod 644 /etc/systemd/system/ssh-reverse-tunnel.service && sudo systemctl daemon-reload && sudo systemctl start ssh-reverse-tunnel.service && sudo systemctl status ssh-reverse-tunnel.service
```

---

## Monitoring & Maintenance

### Check Service Status

```bash
sudo systemctl status ssh-reverse-tunnel.service
```

### View Live Logs

```bash
journalctl -u ssh-tunnel -f
```

### View Recent Logs

```bash
journalctl -u ssh-tunnel -n 50
```

### Run Health Check Script

```bash
cd ~
./check-tunnel.sh
```

### Restart Service Manually

```bash
sudo systemctl restart ssh-reverse-tunnel.service
```

### Stop Service

```bash
sudo systemctl stop ssh-reverse-tunnel.service
```

### Disable Auto-Start on Boot

```bash
sudo systemctl disable ssh-reverse-tunnel.service
```

---

## Service Configuration Details

| Setting | Value |
|---------|-------|
| Service Name | ssh-reverse-tunnel.service |
| Local Port | 22 (Jetson SSH) |
| Remote Port | 2026 (on barl.space) |
| Remote User | shenmu@barl.space |
| Local User | brl |
| Restart Policy | always (5s delay) |
| Keep-Alive Interval | 30 seconds |
| Keep-Alive Count Max | 3 |

### Service File Location
- **Source**: `/home/brl/ssh-reverse-tunnel.service`
- **Installed**: `/etc/systemd/system/ssh-reverse-tunnel.service`

---

## Troubleshooting

### Connection Refused on barl.space

**Symptom**: `ssh -p 2026 brl@localhost` shows "Connection refused"

**Check 1**: Verify service is running on Jetson
```bash
sudo systemctl status ssh-reverse-tunnel.service
```

**Check 2**: Verify correct port (2026) is being used
```bash
ps aux | grep ssh | grep -v grep
```
Look for: `-R 2026:localhost:22`

**Check 3**: Check service logs
```bash
journalctl -u ssh-reverse-tunnel -n 50
```

**Check 4**: Test SSH connection from Jetson
```bash
ssh shenmu@barl.space "echo 'Connection works'"
```

### Service Won't Start

Check logs for errors:
```bash
journalctl -u ssh-reverse-tunnel -n 100 --no-pager
```

### SSH Key Authentication Fails

```bash
# Test with verbose output
ssh -v shenmu@barl.space

# Verify key exists
ls -la ~/.ssh/id_ed25519*

# Check public key on barl.space
cat ~/.ssh/authorized_keys
```

### Port Already in Use

Check what's using the port:
```bash
# On barl.space
ss -tlnp | grep 2026
```

### Firewall Issues

Ensure barl.space firewall allows port 2026:
```bash
# On barl.space
sudo ufw allow 2026/tcp
# or
sudo iptables -I INPUT -p tcp --dport 2026 -j ACCEPT
```

---

## File Locations

| File | Purpose |
|------|---------|
| `~/.ssh/id_ed25519` | SSH private key |
| `~/.ssh/id_ed25519.pub` | SSH public key |
| `~/ssh-reverse-tunnel.service` | Service file source |
| `~/setup-tunnel.sh` | Setup script |
| `~/check-tunnel.sh` | Health check script |
| `~/TUNNEL_SETUP.md` | Setup documentation |
| `~/WORKFLOW.md` | This workflow file |

---

## Maximum Reliability Features

- Auto-start on boot - Service starts automatically with system
- Auto-restart on failure - Restarts within 5 seconds if it crashes
- Keep-alive monitoring - Sends heartbeat every 30 seconds
- Connection failure detection - Exits after 3 failed keep-alives, triggering restart
- Network wait - Waits for network to be ready before starting
- Resource limits - Proper file descriptor limits
- Comprehensive logging - All activity logged to systemd journal

---

## Testing the Tunnel

### From barl.space:

```bash
# Basic connection test
ssh -p 2026 brl@localhost "hostname"

# Run command on Jetson
ssh -p 2026 brl@localhost "uname -a"

# Interactive shell
ssh -p 2026 brl@localhost
```

### Success Indicators:

1. Service shows `active (running)` on Jetson
2. `ps aux | grep ssh` shows `-R 2026:localhost:22`
3. `ssh -p 2026 brl@localhost` connects without password
4. No errors in `journalctl -u ssh-tunnel`

---

## Security Notes

- SSH keys use ed25519 (modern, secure algorithm)
- Password authentication disabled for tunnel
- Service runs as unprivileged user (brl)
- Strict host key checking disabled for automation (consider enabling for production)
- Keep-alive prevents hanging connections
