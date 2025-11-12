# 🚀 Complete Calendar Sync Stack Setup Guide

## 🎯 What We're Building

**The Perfect Calendar Ecosystem:**
```
📱 Mobile (DAVx5/Etar) ↔ 🌐 Tailscale ↔ 🖥️  Server (Radicale) ↔ 🔄 vdirsyncer ↔ 💻 Terminal (ikhal)
```

**Result**: Seamless calendar sync across all devices with your enhanced ikhal as the terminal interface!

---

## 📋 Prerequisites

### System Requirements:
- **Linux server** (for Radicale + Tailscale)
- **Android phone** (for DAVx5 + Etar)
- **Terminal access** (for ikhal setup)

### Package Installation:
```bash
# Arch Linux
sudo pacman -S python-pip radicale vdirsyncer tailscale

# Ubuntu/Debian  
sudo apt install python3-pip radicale vdirsyncer

# Install Tailscale separately on Ubuntu/Debian:
curl -fsSL https://tailscale.com/install.sh | sh
```

---

## 🏗️ Step 1: Install Enhanced ikhal

```bash
# Option A: From your fork (recommended)
git clone https://github.com/YOUR_USERNAME/khal-fork.git
cd khal-fork
pip install --user --break-system-packages .

# Option B: If you publish to PyPI later
pip install --user ikhal-enhanced

# Verify installation
ikhal --version
```

---

## 🌐 Step 2: Set up Tailscale

### On Server:
```bash
# Install and authenticate
sudo systemctl enable --now tailscaled
sudo tailscale up

# Get your Tailscale IP
tailscale ip -4
# Example output: 100.64.1.23
```

### Configure Tailscale (Optional but Recommended):
```bash
# Set a stable hostname
sudo tailscale set --hostname calendar-server

# Enable MagicDNS for easier access
# In Tailscale admin panel: Settings > DNS > Enable MagicDNS
```

---

## 🗄️ Step 3: Configure Radicale Server

### Create Radicale Config:
```bash
mkdir -p ~/.config/radicale
cat > ~/.config/radicale/config << 'EOF'
[server]
hosts = 0.0.0.0:5232

[auth]
type = htpasswd
htpasswd_filename = ~/.config/radicale/users
htpasswd_encryption = bcrypt

[storage]
filesystem_folder = ~/.local/share/radicale/collections

[web]
base_prefix = /

[logging]
level = info
EOF
```

### Create User Authentication:
```bash
# Install htpasswd if not available
sudo pacman -S apache-tools  # Arch
# sudo apt install apache2-utils  # Ubuntu

# Create user (replace 'username' with your desired username)
htpasswd -B -c ~/.config/radicale/users username
# Enter password when prompted
```

### Start Radicale:
```bash
# Test manually first
radicale --config ~/.config/radicale/config

# Set up as systemd service
mkdir -p ~/.config/systemd/user
cat > ~/.config/systemd/user/radicale.service << 'EOF'
[Unit]
Description=Radicale CalDAV/CardDAV server
After=network.target

[Service]
ExecStart=/usr/bin/radicale --config %h/.config/radicale/config
Restart=on-failure

[Install]
WantedBy=default.target
EOF

# Enable and start service
systemctl --user daemon-reload
systemctl --user enable --now radicale

# Check status
systemctl --user status radicale
```

---

## 🔄 Step 4: Set up vdirsyncer

### Install vdirsyncer:
```bash
pip install --user vdirsyncer
```

### Create vdirsyncer Config:
```bash
mkdir -p ~/.config/vdirsyncer
cat > ~/.config/vdirsyncer/config << 'EOF'
[general]
status_path = "~/.local/share/vdirsyncer/status"

[pair calendars]
a = "calendars_local"
b = "calendars_remote" 
collections = ["from a", "from b"]
metadata = ["displayname", "color"]

[storage calendars_local]
type = "filesystem"
path = "~/.local/share/radicale/collections/collection-root/USERNAME"
fileext = ".ics"

[storage calendars_remote]
type = "caldav"
url = "http://localhost:5232/"
username = "username"
password = "your_password"
EOF
```

**Replace in the config:**
- `USERNAME` with your system username (`whoami`)
- `username` with your Radicale username
- `your_password` with your Radicale password

### Initialize vdirsyncer:
```bash
# Create status directory
mkdir -p ~/.local/share/vdirsyncer

# Discover calendars
vdirsyncer discover

# Initial sync
vdirsyncer sync
```

---

## 💻 Step 5: Configure Enhanced ikhal

### Your ikhal will auto-detect the Radicale setup! But you can verify:

```bash
# Check detection
ikhal list  # Should show calendars

# Create a test calendar using enhanced ikhal
ikhal
# Press 'C' to create calendar
# Press 'R' to recolor calendars  
# Press 'T' to toggle visibility
```

### Manual khal config (if needed):
```bash
mkdir -p ~/.config/khal
cat > ~/.config/khal/config << 'EOF'
[calendars]

[[personal]]
path = ~/.local/share/radicale/collections/collection-root/USERNAME/personal
color = light blue

[[work]]
path = ~/.local/share/radicale/collections/collection-root/USERNAME/work
color = light green

[sqlite]
path = ~/.local/share/khal/khal.db

[locale]
local_timezone = America/New_York
timeformat = %H:%M
dateformat = %Y-%m-%d

[default]
default_calendar = personal
EOF
```

---

## 📱 Step 6: Set up Mobile (DAVx5 + Etar)

### Install Apps:
1. **DAVx5** - CalDAV sync client
2. **Etar** - Calendar app

### Configure DAVx5:

1. **Open DAVx5** → Add Account
2. **Login details:**
   - **Base URL**: `http://calendar-server.your-tailnet.ts.net:5232/` 
   - **Username**: Your Radicale username
   - **Password**: Your Radicale password

3. **Select calendars** to sync
4. **Sync** - Should pull all calendars with colors!

### Configure Etar:
1. **Open Etar** 
2. **Select calendars** to display
3. **Verify colors** match your ikhal setup! 🎨

---

## 🔄 Step 7: Set up Automatic Sync

### vdirsyncer Cron Job:
```bash
# Edit crontab
crontab -e

# Add sync every 15 minutes
*/15 * * * * /home/USERNAME/.local/bin/vdirsyncer sync >/dev/null 2>&1

# Or use systemd timer (more modern):
mkdir -p ~/.config/systemd/user

# Timer file
cat > ~/.config/systemd/user/vdirsyncer.timer << 'EOF'
[Unit]
Description=vdirsyncer sync timer
Requires=vdirsyncer.service

[Timer]
OnCalendar=*:0/15
Persistent=true

[Install]
WantedBy=timers.target
EOF

# Service file
cat > ~/.config/systemd/user/vdirsyncer.service << 'EOF'
[Unit]
Description=vdirsyncer sync

[Service]
Type=oneshot
ExecStart=%h/.local/bin/vdirsyncer sync
EOF

# Enable timer
systemctl --user daemon-reload
systemctl --user enable --now vdirsyncer.timer
```

---

## 🧪 Step 8: Test the Complete Stack

### Test Flow:
1. **Create event in ikhal** (press `n` for new event)
2. **Wait for sync** (or run `vdirsyncer sync`)
3. **Check Radicale** web interface: `http://localhost:5232`
4. **Check mobile** - event should appear in Etar
5. **Create event on mobile** - should sync to ikhal

### Troubleshooting:
```bash
# Check Radicale logs
systemctl --user status radicale
journalctl --user -u radicale -f

# Check vdirsyncer
vdirsyncer -v sync

# Check ikhal detection
python3 -c "
from khal.ui import CalendarCollection
# Your detection will automatically work!
"
```

---

## 🎉 Step 9: Advanced Features

### Your Enhanced ikhal Features:
- **`C`** - Create calendars (auto-detected backend)
- **`R`** - Recolor with perfect mobile sync
- **`T`** - Toggle calendar visibility  
- **`D`** - Delete with safety checks

### Tailscale Goodies:
```bash
# Access from anywhere
ssh username@calendar-server.your-tailnet.ts.net

# Mobile access works globally (through Tailscale app)
# Web interface: http://calendar-server.your-tailnet.ts.net:5232
```

### Color Consistency:
Your enhanced ikhal automatically ensures:
- **Terminal colors** (ikhal) ✅
- **CalDAV colors** (Radicale) ✅  
- **Mobile colors** (DAVx5/Etar) ✅
- **Perfect sync** across all devices! 🎨

---

## 📋 Quick Setup Summary

```bash
# 1. Enhanced ikhal
git clone YOUR_REPO && cd khal-fork && pip install --user .

# 2. Tailscale  
sudo tailscale up

# 3. Radicale
htpasswd -B -c ~/.config/radicale/users username
systemctl --user enable --now radicale

# 4. vdirsyncer
vdirsyncer discover && vdirsyncer sync
systemctl --user enable --now vdirsyncer.timer

# 5. Mobile: Install DAVx5 + Etar, configure with Tailscale IP

# 6. Test: Create events everywhere! 🎉
```

---

## 🏆 What You Get

**Perfect Calendar Ecosystem:**
- ✅ **Enhanced terminal interface** with colorful management
- ✅ **Secure remote access** via Tailscale  
- ✅ **Automatic synchronization** every 15 minutes
- ✅ **Mobile integration** with color consistency
- ✅ **Self-hosted privacy** - your data stays yours
- ✅ **Works anywhere** - home, office, travel

**Your enhanced ikhal makes this setup incredibly user-friendly with automatic detection and colorful management! 🚀**