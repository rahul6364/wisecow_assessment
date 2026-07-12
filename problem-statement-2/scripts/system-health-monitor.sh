#!/bin/bash

CPU_THRESHOLD=80
MEMORY_THRESHOLD=80
DISK_THRESHOLD=80

LOG_FILE="../logs/system-health.log"

echo "========================================"
echo "System Health Monitoring Report"
echo "Generated: $(date)"
echo "========================================"

CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print int($2 + $4)}')
echo "CPU Usage : ${CPU_USAGE}%"

if [ "$CPU_USAGE" -gt "$CPU_THRESHOLD" ]; then
    echo "[ALERT] High CPU Usage!" | tee -a "$LOG_FILE"
fi
echo

MEMORY_USAGE=$(free | awk '/Mem:/ {printf("%.0f"), $3/$2 * 100}')
echo "Memory Usage : ${MEMORY_USAGE}%"

if [ "$MEMORY_USAGE" -gt "$MEMORY_THRESHOLD" ]; then
    echo "[ALERT] High Memory Usage!" | tee -a "$LOG_FILE"
fi
echo

DISK_USAGE=$(df -h / | awk 'NR==2 {gsub("%",""); print $5}')
echo "Disk Usage : ${DISK_USAGE}%"

if [ "$DISK_USAGE" -gt "$DISK_THRESHOLD" ]; then
    echo "[ALERT] High Disk Usage!" | tee -a "$LOG_FILE"
fi

echo

# Running Processes
PROCESS_COUNT=$(ps -e --no-headers | wc -l)

echo "Running Processes : ${PROCESS_COUNT}"

echo

echo "========================================"
echo "System Health Check Completed"
echo "========================================"