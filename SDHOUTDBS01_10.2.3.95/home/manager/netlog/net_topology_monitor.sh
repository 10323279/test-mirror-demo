#!/bin/bash
LOG_FILE="/home/manager/netlog/net_topology_result.log"

echo "log: $LOG_FILE"

while true; do
    ss -ntup | grep -E 'ESTAB|UNCONN' | grep -v '127.0.0.1' | grep -v '\[::1\]' | awk '$5 !~ /:22$/ && $6 !~ /:22$/ {print $1, $5, $6, $7}' >> $LOG_FILE

    sort -u $LOG_FILE -o $LOG_FILE

# n 秒間隔で実行してください。
    sleep 15
done

