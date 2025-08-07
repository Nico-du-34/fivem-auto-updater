# FiveM Auto-Updater - Quick Start Guide

## 🚀 One-Command Setup

```bash
cd /root/nocturn_dev
chmod +x start_fivem.sh
./start_fivem.sh
```

## 📋 Essential Commands

```bash
# Check server status
./fivem_updater.sh status

# Manual update check
./fivem_updater.sh update

# Restart server
./fivem_updater.sh restart

# System diagnostics
./test_system.sh
```

## 📊 Monitoring

```bash
# Watch logs in real-time
tail -f update.log

# Check cron jobs
crontab -l

# View recent updates
tail -20 update.log
```

## ⚙️ Configuration

- **Auto-updates**: Daily at midnight (configured automatically)
- **Broken version protection**: Enabled by default
- **Backup system**: Automatic before each update
- **Logs**: `update.log` and `cron.log`

## 🔧 Troubleshooting

```bash
# If server won't start
./fivem_updater.sh restart

# If updates fail
./test_system.sh

# If screen session issues
screen -ls
screen -S nocturn_dev -X quit
./fivem_updater.sh start
```

## 📚 Full Documentation

- `README.md` - Bilingual (EN/FR) complete guide
- `README_EN.md` - English-only detailed documentation
- `README_AUTOMATION.md` - French automation guide

---

**System Status**: ✅ Operational  
**Current Version**: 17871  
**Next Auto-Check**: Midnight daily

---

## 🚀 Hosting Partner

**AN Hosting** - Professional server hosting  
**Visit:** [https://anhosting.fr](https://anhosting.fr) 