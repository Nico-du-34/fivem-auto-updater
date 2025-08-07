# FiveM Auto-Updater System

A complete automation solution for FiveM server maintenance that automatically manages updates using the [fivem-artifacts-db](https://github.com/jgscripts/fivem-artifacts-db) API.

## 🎯 Overview

This system provides intelligent FiveM server management with:
- **Automatic daily updates** at midnight
- **Broken version detection** to avoid problematic artifacts
- **Smart backup and restore** functionality
- **Screen session management** for server persistence
- **Comprehensive logging** and monitoring

## ✨ Key Features

- ✅ **Zero-downtime updates** with automatic server restart
- ✅ **Intelligent version checking** - only updates when necessary
- ✅ **Broken artifact protection** - avoids known problematic versions
- ✅ **Automatic rollback** in case of update failures
- ✅ **Detailed audit logs** for all operations
- ✅ **Cron-based scheduling** for hands-off operation
- ✅ **Dependency management** - auto-installs required tools

## 🚀 Quick Start

### First Time Setup

```bash
cd /root/nocturn_dev
chmod +x start_fivem.sh
./start_fivem.sh
```

This one-command setup will:
1. Install all required dependencies (curl, jq, wget, screen)
2. Configure automatic daily updates at midnight
3. Download and install the latest recommended FiveM artifact
4. Start the server with proper screen session management

### Available Commands

```bash
# Start the server (first time or restart)
./fivem_updater.sh start

# Check for updates manually
./fivem_updater.sh update

# Check server status and current version
./fivem_updater.sh status

# Restart the server
./fivem_updater.sh restart

# Run complete system diagnostics
./test_system.sh
```

## 🔧 How It Works

### Daily Update Process (Midnight)

1. **API Check**: Queries the FiveM artifacts database for recommended version
2. **Version Comparison**: Compares current vs recommended version
3. **Broken Version Check**: Verifies recommended version isn't marked as broken
4. **Smart Update**: Only downloads if update is needed and safe
5. **Backup Creation**: Safeguards current version before update
6. **Installation**: Extracts and installs new artifact
7. **Server Restart**: Automatically restarts with new version
8. **Logging**: Records all operations for audit trail

### Broken Version Protection

The system integrates with the community-maintained database of broken FiveM artifacts. If the recommended version is marked as broken, the system will:
- Skip the update
- Keep the current stable version
- Log the decision for transparency
- Continue normal operation

### Backup and Recovery

Before any update:
- Current version is backed up with timestamp
- If update fails, automatic rollback occurs
- Previous version is restored seamlessly
- Server continues running with stable version

## 📁 System Architecture

```
nocturn_dev/
├── fivem_updater.sh      # Main update engine (7.3KB)
├── start_fivem.sh        # Setup and startup script (2.3KB)
├── setup_cron.sh         # Cron job configuration (1.2KB)
├── test_system.sh        # System diagnostics (3.6KB)
├── current_version.txt   # Version tracking
├── update.log           # Update operation logs
├── cron.log             # Scheduled task logs
├── README.md            # Bilingual documentation
├── README_EN.md         # English documentation
├── README_AUTOMATION.md # French documentation
├── alpine/              # FiveM server files
├── txData/              # Server data directory
└── run.sh               # Original server launcher
```

## 📊 Monitoring and Logs

### Log Files

- **`update.log`**: Detailed update operations with timestamps
- **`cron.log`**: Scheduled task execution logs

### Example Log Output

```
[2025-01-08 02:10:35] === Starting update check ===
[2025-01-08 02:10:36] Recommended version: 17871
[2025-01-08 02:10:36] Current version: 17870
[2025-01-08 02:10:37] Downloading artifact version 17871
[2025-01-08 02:10:45] Successfully installed artifact version 17871
[2025-01-08 02:10:46] Server restarted successfully
[2025-01-08 02:10:46] === Update completed successfully ===
```

### Real-time Monitoring

```bash
# Watch update logs in real-time
tail -f update.log

# Monitor cron job execution
tail -f cron.log

# Check server status
./fivem_updater.sh status
```

## ⚙️ Configuration

### Change Update Schedule

Edit `setup_cron.sh` and modify the cron expression:

```bash
# Current: Daily at midnight
CRON_JOB="0 0 * * * $UPDATER_SCRIPT update >> $SCRIPT_DIR/cron.log 2>&1"

# Examples:
# Every 6 hours: "0 */6 * * *"
# Twice daily: "0 6,18 * * *"
# Weekly: "0 0 * * 0"
```

### Disable Automatic Updates

```bash
crontab -r  # Remove all scheduled tasks
```

### Re-enable Automatic Updates

```bash
./setup_cron.sh
```

## 🔍 Troubleshooting

### Common Issues

#### Server Won't Start
```bash
# Check server status
./fivem_updater.sh status

# View recent logs
tail -20 update.log

# Manual restart
./fivem_updater.sh restart
```

#### Update Failures
```bash
# Check for broken versions
curl -s https://artifacts.jgscripts.com/json | jq '.brokenArtifacts'

# Manual update attempt
./fivem_updater.sh update

# Verify cron job
crontab -l
```

#### Screen Session Issues
```bash
# List all screen sessions
screen -ls

# Kill problematic session
screen -S nocturn_dev -X quit

# Restart server
./fivem_updater.sh start
```

### System Diagnostics

Run the comprehensive test suite:

```bash
./test_system.sh
```

This will check:
- All required files and dependencies
- API connectivity and response
- Server status and version
- Screen session health
- Cron job configuration
- Log file integrity

## 🛡️ Security Features

- **Broken version detection** prevents installation of problematic artifacts
- **Automatic backups** ensure no data loss during updates
- **Rollback capability** provides instant recovery from failed updates
- **Detailed logging** creates audit trail for all operations
- **Dependency verification** ensures all required tools are available

## 📋 System Requirements

- **OS**: Linux (Debian/Ubuntu recommended)
- **Access**: Root or sudo privileges
- **Network**: Internet connection for API access
- **Memory**: Minimum 2GB RAM
- **Storage**: 10GB free disk space
- **Dependencies**: curl, jq, wget, screen (auto-installed)

## 🔗 Related Resources

- [FiveM Official Website](https://fivem.net/)
- [FiveM Artifacts Database](https://github.com/jgscripts/fivem-artifacts-db)
- [FiveM Artifacts Website](https://artifacts.jgscripts.com/)
- [FiveM Documentation](https://docs.fivem.net/)

## 📞 Support

### Before Asking for Help

1. **Check the logs**: `tail -50 update.log`
2. **Run diagnostics**: `./test_system.sh`
3. **Verify status**: `./fivem_updater.sh status`
4. **Check cron jobs**: `crontab -l`

### Common Solutions

- **API connectivity issues**: Check internet connection
- **Permission errors**: Ensure root/sudo access
- **Update failures**: Check for broken versions in database
- **Screen session problems**: Kill and restart with `./fivem_updater.sh restart`

## 📄 License

This project is released into the public domain. See LICENSE file for details.

---

## 🚀 Hosting Partner

### AN Hosting - Professional Game Server Hosting

Looking for reliable hosting for your server? Check out [AN Hosting](https://anhosting.fr) for professional game server hosting solutions.

**Features:**
- 24/7 technical support
- DDoS protection
- Automatic backups
- Global server locations

**Visit:** [https://anhosting.fr](https://anhosting.fr)

---

**Note**: This system is designed to be robust and self-healing. It will automatically recover from most common errors and maintain server uptime even during update processes. 