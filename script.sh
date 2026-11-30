#!/bin/bash

read -p "Введите адрес для пинга: " address

if [ -z "$address" ]; then
    echo "Адрес не указан."
    exit 1
fi

fail_count=0

while true
do
    ping_result=$(ping -c 1 -W 1 "$address" 2>&1)

    if [ $? -eq 0 ]; then
        fail_count=0
        ping_time=$(echo "$ping_result" | awk -F'/' '/^(rtt|round-trip)/ { print $5 }')
        if awk -v t="$ping_time" 'BEGIN { exit !(t > 100) }'; then
            echo "Время пинга превышает 100 мс: $ping_time мс"
        else
            echo "$address доступен. Ping: $ping_time мс"
        fi
    else
        ((fail_count++))

        if [ "$fail_count" -ge 3 ]; then
            echo "Три последовательные попытки ping не удались!"
        fi
    fi

    sleep 1
done
