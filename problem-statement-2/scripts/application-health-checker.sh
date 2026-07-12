#!/bin/bash

URL=$1
LOG_FILE="../logs/application-health.log"


if [ -z "$URL" ]; then
    echo "Usage: ./application-health-check.sh <URL>"
    exit 1
fi

echo "========================================"
echo " Application Health Checker"
echo " Generated: $(date)"
echo "========================================"

echo "Checking URL: $URL"
echo

HTTP_STATUS=$(curl -o /dev/null -s -w "%{http_code}" --connect-timeout 5 "$URL")

echo "HTTP Status Code: $HTTP_STATUS"

if [[ "$HTTP_STATUS" =~ ^2|^3 ]]; then
    echo "[OK] Application Status: UP"
elif [ "$HTTP_STATUS" = "000" ]; then
    echo "[ALERT] Application Status: DOWN"
    echo "Reason: Unable to connect to the server."
else
    echo "[ALERT] Application Status: DOWN"
    echo "Reason: HTTP Error $HTTP_STATUS"
fi

echo
echo "========================================"
echo " Health Check Completed"
echo "========================================"

# Log the result
echo "$(date) | URL: $URL | HTTP Status: $HTTP_STATUS" >> "$LOG_FILE"