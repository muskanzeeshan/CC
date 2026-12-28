#!/bin/bash

LOG_FILE="/var/log/backend-health.log"

BACKENDS=(
    "web-1:10.0.10.133"
    "web-2:10.0.10.73"
    "web-3:10.0.10.155"
)

while true
do
    for backend in "${BACKENDS[@]}"
    do
        name="${backend%%:*}"
        ip="${backend##*:}"

        if curl -fsS --connect-timeout 3 --max-time 5 \
            "http://$ip/" > /dev/null; then

            echo "$(date) - $name ($ip): HEALTHY" | tee -a "$LOG_FILE"

        else

            echo "$(date) - ALERT: $name ($ip): FAILED" | tee -a "$LOG_FILE"

            logger -t backend-health "ALERT: $name is unavailable"
        fi
    done

    sleep 30
done
