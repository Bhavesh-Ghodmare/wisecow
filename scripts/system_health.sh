#!/usr/bin/env bash

CPU_LIMIT=80
MEMORY_LIMIT=80
DISK_LIMIT=80
LOG_FILE="system-health.log"

cpu_usage=$(top -bn1 | awk -F'[, ]+' '/Cpu\(s\)/ {for (i=1;i<=NF;i++) if ($i=="id") print 100-$(i-1)}' | cut -d. -f1)
memory_usage=$(free | awk '/Mem:/ {printf "%.0f", $3/$2*100}')
disk_usage=$(df / | awk 'NR==2 {gsub("%","",$5); print $5}')

echo "System health check: $(date)" | tee -a "$LOG_FILE"
echo "CPU: ${cpu_usage:-unknown}% | Memory: ${memory_usage}% | Disk: ${disk_usage}%" | tee -a "$LOG_FILE"

if [ "${cpu_usage:-0}" -gt "$CPU_LIMIT" ]; then
  echo "ALERT: CPU is above ${CPU_LIMIT}%" | tee -a "$LOG_FILE"
fi

if [ "$memory_usage" -gt "$MEMORY_LIMIT" ]; then
  echo "ALERT: Memory is above ${MEMORY_LIMIT}%" | tee -a "$LOG_FILE"
fi

if [ "$disk_usage" -gt "$DISK_LIMIT" ]; then
  echo "ALERT: Disk is above ${DISK_LIMIT}%" | tee -a "$LOG_FILE"
fi

echo "Top running processes:" | tee -a "$LOG_FILE"
ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6 | tee -a "$LOG_FILE"