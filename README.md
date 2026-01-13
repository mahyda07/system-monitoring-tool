# 🛡️ System Guard

System Guard is a Linux system monitoring and security analysis tool written in Bash.

It provides a real-time overview of system health and detects suspicious SSH login activity by analyzing authentication logs.

## 🚀 Features

- Displays system information (hostname, user, date)
- Monitors CPU load, memory usage, and disk usage
- Lists high CPU-consuming processes
- Detects failed SSH login attempts
- Prevents duplicate log counting using a persistent state file
- Generates alerts when suspicious activity exceeds a threshold

## 🔐 Security Monitoring

System Guard scans `/var/log/auth.log` for SSH failed password attempts and:
- Counts only **new log entries**
- Avoids infinite loops or duplicate alerts
- Triggers alerts when a configurable threshold is exceeded

## 🛠️ Technologies Used

- Bash scripting
- Linux system tools (`top`, `free`, `df`, `awk`, `sed`, `grep`)
- Log analysis & state tracking

## 📦 Usage

```bash
chmod +x sys_guard.sh
sudo ./sys_guard.sh

a
