# 🐧 Linux System Monitoring & Application Health Checker

![Bash](https://img.shields.io/badge/bash-%234EAA25.svg?style=flat-square&logo=gnu-bash&logoColor=white)
![Linux](https://img.shields.io/badge/Linux-FCC624?style=flat-square&logo=linux&logoColor=black)
![MIT License](https://img.shields.io/badge/License-MIT-blue?style=flat-square)

Automated system utilities containing production-inspired shell scripts for infrastructure resource tracking and real-time application status monitoring.

---

## 📖 Project Overview

This sub-project delivers a localized administration kit designed to automate operating system parameter checking and remote application validation:
1. **System Health Monitor**: A scheduler-ready daemon script checking core device status (CPU, memory load, disk utilization, process counts) and raising warning alerts when pre-configured safety margins are exceeded.
2. **Application Health Checker**: A connection diagnostic script that queries remote endpoints, evaluates response status headers (UP/DOWN classification), logs status histories, and handles unreachable servers gracefully.

These scripts are built natively in Bash, optimizing standard POSIX tools to eliminate heavy agent dependencies on target hosts.

---

## 🎯 Objectives

- [x] **System Health Monitoring**: Active scanning of host processes, disk capacity, RAM allocation, and processing units.
- [x] **Application Health Checker**: Real-time HTTP/HTTPS endpoints diagnosis with status-based classifications.
- [x] **Self-Contained Logs Management**: Storing structured historical events inside a designated location for troubleshooting.

---

## ✨ Features

- **Alerting thresholds**: Dynamically monitors usage margins (default 80%) for memory, processor, and disk partitions.
- **Diagnostic checking**: Distinguishes between normal responses (2xx and 3xx), server failure responses (4xx/5xx), and network timeouts (000).
- **Console and persistent logging**: Automatically mirrors warning alerts and logs records using system timestamps.
- **Lightweight deployment**: Built using system tools (`df`, `free`, `ps`, `top`, and `curl`).

---

## 📁 Project Structure

```
problem-statement-2/
├── scripts/
│   ├── system-health-monitor.sh       # System metrics collection script
│   └── application-health-checker.sh  # HTTP/HTTPS endpoints status diagnostic script
├── logs/
│   ├── system-health.log              # Target log file for system alerts
│   └── application-health.log         # Target log file for endpoint transactions
└── README.md                          # Project documentation
```

---

## 📋 Prerequisites

To run these utilities, ensure the host environment includes:
- **Operating System**: Linux (Ubuntu, Debian, or Windows Subsystem for Linux (WSL)).
- **Binaries**: Bash shell runner (`/bin/bash`), `curl`, and standard system metrics utilities (`top`, `free`, `df`, `ps`).

---

## 📊 Script 1: System Health Monitoring

This script collects telemetry details from core operating system subsystems:
- **CPU**: Extracted from `top` process tables calculating actual user and system usage.
- **Memory**: Derived from `free` calculations matching active usage patterns.
- **Disk Partition**: Scans `/` (Root directory mount) using the `df` command.
- **Running Processes**: Returns the exact active task count utilizing `ps`.

### Threshold and Alert Configuration
By default, thresholds are defined directly at the top of [.scripts/system-health-monitor.sh](file:///c:/cloudOps/wisecow/problem-statement-2/scripts/system-health-monitor.sh):
```bash
CPU_THRESHOLD=80
MEMORY_THRESHOLD=80
DISK_THRESHOLD=80
```
If usage matches or exceeds these limits, a warning alert is outputted to the console and appended to [logs/system-health.log](file:///c:/cloudOps/wisecow/problem-statement-2/logs/system-health.log).

### Execution Command:
```bash
# Set execution permissions
chmod +x scripts/system-health-monitor.sh

# Run the health check script
./scripts/system-health-monitor.sh
```

### Sample Console Output (Normal):
```
========================================
System Health Monitoring Report
Generated: Sun Jul 12 23:05:00 UTC 2026
========================================
CPU Usage : 12%

Memory Usage : 45%

Disk Usage : 61%

Running Processes : 104

========================================
System Health Check Completed
========================================
```

### Sample Console Output (Alert Warning):
```
========================================
System Health Monitoring Report
Generated: Sun Jul 12 23:08:00 UTC 2026
========================================
CPU Usage : 88%
[ALERT] High CPU Usage!

Memory Usage : 45%

Disk Usage : 85%
[ALERT] High Disk Usage!

Running Processes : 110

========================================
System Health Check Completed
========================================
```

---

## 🌐 Script 2: Application Health Checker

This tool takes a target URL argument, triggers a silent network request using `curl`, and reports the server status:
- **UP**: Returns success status codes inside the HTTP standard ranges `2xx` and `3xx`.
- **DOWN (HTTP Error)**: Returns standard server/client error codes (e.g. `404`, `500`, `503`).
- **DOWN (Connection Timeout/Failure)**: Intercepts network failure exceptions, outputting an HTTP code `000` mapping.

### Execution Command:
```bash
# Set execution permissions
chmod +x scripts/application-health-checker.sh

# Execute targeting an active address
./scripts/application-health-checker.sh https://google.com
```

### Sample Output (UP):
```
========================================
 Application Health Checker
 Generated: Sun Jul 12 23:10:00 UTC 2026
========================================
Checking URL: https://google.com

HTTP Status Code: 200
[OK] Application Status: UP

========================================
 Health Check Completed
========================================
```

### Sample Output (DOWN - Server Error):
```
========================================
 Application Health Checker
 Generated: Sun Jul 12 23:12:00 UTC 2026
========================================
Checking URL: https://httpbin.org/status/500

HTTP Status Code: 500
[ALERT] Application Status: DOWN
Reason: HTTP Error 500

========================================
 Health Check Completed
========================================
```

### Sample Output (DOWN - Unreachable Host):
```
========================================
 Application Health Checker
 Generated: Sun Jul 12 23:14:00 UTC 2026
========================================
Checking URL: http://invalid-address.xyz

HTTP Status Code: 000
[ALERT] Application Status: DOWN
Reason: Unable to connect to the server.

========================================
 Health Check Completed
========================================
```

---

## 📝 Logs

Both scripts support automatic file logging:
- System alerts are appended directly to [logs/system-health.log](file:///c:/cloudOps/wisecow/problem-statement-2/logs/system-health.log).
- Endpoint status transactions are logged sequentially inside [logs/application-health.log](file:///c:/cloudOps/wisecow/problem-statement-2/logs/application-health.log) in the format:
  ```
  Sun Jul 12 23:10:00 UTC 2026 | URL: https://google.com | HTTP Status: 200
  ```

---

## 📊 Assessment Requirement Mapping

| Requirement | Implementation Status |
|:---|:---:|
| **Monitor CPU** | ✅ |
| **Monitor Memory** | ✅ |
| **Monitor Disk** | ✅ |
| **Monitor Processes** | ✅ |
| **Threshold Alerts** | ✅ |
| **Console Logging** | ✅ |
| **Log File Support** | ✅ |
| **HTTP Status Checking** | ✅ |
| **Detect UP/DOWN** | ✅ |

---

## 📸 Screenshots

### 1. System Health Monitoring Script

![System Health Monitoring](screenshots/system-health-monitor.png)

> Demonstrates CPU, Memory, Disk, and Process monitoring with threshold-based status checks.

---

### 2. Application Health Checker

![Application Health Checker](screenshots/application-health-checker.png)

> Demonstrates application health verification using HTTP status codes and reports whether the application is UP or DOWN.

---

## 🚀 Future Improvements

To scale these utilities for standard enterprise production workloads:
1. **Notifications Channel**: Add native integration triggers forwarding alerts directly to Slack webhooks or email alerts.
2. **Prometheus Exporters**: Convert console output into metrics endpoints to allow Prometheus scraping.
3. **Grafana Dashboards**: Create dedicated system health dashboards.
4. **Cron Scheduling**: Set up cron parameters to execute status checks automatically:
   - Run system checks every 5 minutes: `*/5 * * * *`
   - Run application checker every minute: `* * * * *`

---

## 👤 Author

**Rahul K U**
- *B.E. Computer Science Engineering*
- *Specialization*: DevOps | Cloud Infrastructure | Kubernetes | Automation
- [GitHub Profile](https://github.com/rahul6364)
