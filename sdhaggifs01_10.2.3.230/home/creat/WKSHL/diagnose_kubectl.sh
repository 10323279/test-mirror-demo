#!/bin/bash
# ============================================
# 文件名: diagnose_kubectl_fd.sh
# 功能  : 抓取 cloud-image 容器和宿主机 kubectl exec FD 使用情况
# 使用  : ./diagnose_kubectl_fd.sh
# 输出  : /home/creat/diagnose/log_YYYYMMDD_HHMMSS.txt
# ============================================

HOME_DIR=/home/creat/WKSHL/diagnose
mkdir -p $HOME_DIR

TIMESTAMP=$(date +%Y%m%d_%H%M%S)
LOG_FILE=${HOME_DIR}/log_${TIMESTAMP}.txt

echo "==== DIAGNOSE START: ${TIMESTAMP} ====" | tee -a $LOG_FILE

# -----------------------------
# 宿主机资源
# -----------------------------
echo -e "\n--- HOST RESOURCE ---" | tee -a $LOG_FILE

echo "# ulimit -n (per process FD limit)" | tee -a $LOG_FILE
ulimit -n | tee -a $LOG_FILE

echo "# System-wide file descriptor usage" | tee -a $LOG_FILE
cat /proc/sys/fs/file-nr | tee -a $LOG_FILE

echo "# TCP connection summary" | tee -a $LOG_FILE
ss -s | tee -a $LOG_FILE

echo "# kubectl exec processes and FD usage on host" | tee -a $LOG_FILE
for pid in $(ps -eo pid,cmd | grep "kubectl exec" | grep -v grep | awk '{print $1}'); do
    fd_count=$(ls /proc/$pid/fd 2>/dev/null | wc -l)
    echo "PID=$pid, FD=$fd_count, CMD=$(cat /proc/$pid/cmdline | tr '\0' ' ')" | tee -a $LOG_FILE
done

# -----------------------------
# 容器资源
# -----------------------------
echo -e "\n--- CONTAINER RESOURCE (cloud-image) ---" | tee -a $LOG_FILE

# 1. 容器内 ulimit
echo "# ulimit -n in container" | tee -a $LOG_FILE
docker exec cloud-image bash -c "ulimit -n" | tee -a $LOG_FILE

# 2. 容器内 TCP connections
echo "# TCP summary in container" | tee -a $LOG_FILE
docker exec cloud-image ss -s | tee -a $LOG_FILE

# 3. 容器内 kubectl exec processes and FD usage
echo "# kubectl exec processes and FD usage in container" | tee -a $LOG_FILE
docker exec cloud-image bash -c "
for pid_path in /proc/[0-9]*; do
    pid=\$(basename \$pid_path)
    cmdline_file=\$pid_path/cmdline
    if [ -f \$cmdline_file ]; then
        cmdline=\$(tr '\0' ' ' < \$cmdline_file)
        if [[ \$cmdline == *'kubectl exec'* ]]; then
            fd_count=\$(ls -1 \$pid_path/fd 2>/dev/null | wc -l)
            echo PID=\$pid, FD=\$fd_count, CMD=\$cmdline
        fi
    fi
done
" | tee -a $LOG_FILE

echo -e "\n==== DIAGNOSE END ====" | tee -a $LOG_FILE

echo "Log saved to $LOG_FILE"
