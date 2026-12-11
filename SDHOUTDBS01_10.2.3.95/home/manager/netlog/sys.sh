#!/bin/bash
# Consolidated Linux system inspection script - all-in-one

OUTPUT="linux_inspect_$(date +%Y%m%d_%H%M%S).txt"

{
echo "==================== SYSTEM INFO ===================="
echo "Hostname: $(hostname)"
echo "Date: $(date)"
echo "Uptime:"
uptime
echo

echo "==================== OS INFO ========================"
cat /etc/os-release 2>/dev/null
uname -a
echo

echo "==================== CPU INFO ======================="
lscpu 2>/dev/null
echo

echo "==================== MEMORY INFO ===================="
free -h
echo

echo "==================== DISK INFO ======================"
df -h
lsblk
echo

echo "==================== NETWORK INFO ==================="
ip addr
echo
ip route
echo

echo "==================== LISTENING PORTS ================"
ss -tulnp 2>/dev/null
echo

echo "==================== ACTIVE CONNECTIONS ============="
echo "---- Inbound (Foreign IP -> This host) ----"
ss -antp | awk '$1=="ESTAB" && $5 !~ /127.0.0.1/ {print}'
echo
echo "---- Outbound (This host -> External IP) ----"
ss -antp | awk '$1=="ESTAB" && $4 !~ /127.0.0.1/ {print}'
echo

echo "==================== TOP PROCESSES ==================="
echo "---- Top 20 by CPU ----"
ps aux --sort=-%cpu | head -20
echo
echo "---- Top 20 by Memory ----"
ps aux --sort=-%mem | head -20
echo

echo "==================== RUNNING SERVICES ================"
systemctl list-units --type=service --state=running 2>/dev/null
echo

echo "==================== INSTALLED PACKAGES =============="
if command -v dpkg >/dev/null 2>&1; then
    dpkg -l
elif command -v rpm >/dev/null 2>&1; then
    rpm -qa
fi
echo

echo "==================== CRON JOBS ======================="
echo "Root Crontab:"
crontab -l 2>/dev/null
echo
echo "/etc/crontab:"
cat /etc/crontab 2>/dev/null
echo

echo "==================== LOGIN HISTORY ==================="
last -n 20
echo

echo "==================== CURRENT LOGINS ================="
who
echo

echo "==================== JAVA / DB VERSIONS =============="
java -version 2>&1
mysql --version 2>/dev/null
psql --version 2>/dev/null
nginx -v 2>&1
echo

echo "==================== VIRTUALIZATION CHECK ============"
echo "---- Virtualization detection ----"
if command -v systemd-detect-virt >/dev/null 2>&1; then
    VIRT=$(systemd-detect-virt)
    echo "Virtualization type: $VIRT"
else
    echo "Cannot detect virtualization type"
fi
echo
echo "---- DMI info ----"
if command -v dmidecode >/dev/null 2>&1; then
    dmidecode -s system-manufacturer 2>/dev/null
    dmidecode -s system-product-name 2>/dev/null
fi
echo
echo "---- Google Cloud (GCP) check ----"
if curl -s --connect-timeout 2 -H "Metadata-Flavor: Google" \
   http://metadata.google.internal/computeMetadata/v1/instance/name >/dev/null 2>&1; then
    echo "Running on Google Cloud (GCP)"
    echo "Instance name:"
    curl -s -H "Metadata-Flavor: Google" \
      http://metadata.google.internal/computeMetadata/v1/instance/name
    echo
    echo "Machine type:"
    curl -s -H "Metadata-Flavor: Google" \
      http://metadata.google.internal/computeMetadata/v1/instance/machine-type
    echo
    echo "Zone:"
    curl -s -H "Metadata-Flavor: Google" \
      http://metadata.google.internal/computeMetadata/v1/instance/zone
else
    echo "Not Google Cloud"
fi
echo

echo "==================== TOMCAT CHECK ==================="
ps -ef | grep tomcat | grep -v grep
if command -v catalina.sh >/dev/null 2>&1; then
    catalina.sh version 2>/dev/null
fi
find / -type d -name "tomcat*" 2>/dev/null | head -10
echo
echo "Tomcat listening ports:"
ss -tulnp 2>/dev/null | grep java
echo

echo "==================== DOCKER CHECK ==================="
if command -v docker >/dev/null 2>&1; then
    echo "Docker Version:"
    docker version
    echo
    echo "Docker Info:"
    docker info
    echo
    echo "Running Containers:"
    docker ps
    echo
    echo "All Containers:"
    docker ps -a
    echo
    echo "Docker Images:"
    docker images
    echo
    echo "Docker Network:"
    docker network ls
    echo
    echo "Docker Stats (Snapshot):"
    docker stats --no-stream
    echo
    echo "Docker Container Ports:"
    docker ps --format "table {{.Names}}\t{{.Ports}}"
else
    echo "Docker not installed"
fi
echo

echo "==================== FIREWALL CHECK ================="
echo "---- firewalld status ----"
if command -v firewall-cmd >/dev/null 2>&1; then
    systemctl is-active firewalld 2>/dev/null
    firewall-cmd --state 2>/dev/null
    echo "Default zone:"
    firewall-cmd --get-default-zone 2>/dev/null
    echo "Open ports:"
    firewall-cmd --list-ports 2>/dev/null
    echo "---- firewalld log-denied (compatible check) ----"
    if systemctl is-active firewalld >/dev/null 2>&1; then
        echo "firewalld is running"
        if firewall-cmd --help 2>/dev/null | grep -q log-denied; then
            firewall-cmd --get-log-denied 2>/dev/null
        else
            grep LogDenied /etc/firewalld/firewalld.conf 2>/dev/null
        fi
    else
        echo "firewalld is not running"
    fi
else
    echo "firewalld not installed"
fi
echo
echo "---- ufw status ----"
if command -v ufw >/dev/null 2>&1; then
    ufw status verbose
else
    echo "ufw not installed"
fi
echo
echo "---- iptables status ----"
if command -v iptables >/dev/null 2>&1; then
    iptables -L -n -v
else
    echo "iptables not installed"
fi
echo
echo "---- nftables status ----"
if command -v nft >/dev/null 2>&1; then
    nft list ruleset
else
    echo "nftables not installed"
fi
echo
echo "---- Recent firewall-related log (last 100) ----"
if [ -f /var/log/messages ]; then
    grep -i "denied\|reject\|drop" /var/log/messages 2>/dev/null | tail -100
elif [ -f /var/log/syslog ]; then
    grep -i "denied\|reject\|drop" /var/log/syslog 2>/dev/null | tail -100
else
    journalctl -n 100 2>/dev/null | grep -i "denied\|reject\|drop"
fi
echo

echo "==================== SECURITY CHECK =================="
echo "SUID files (top 20):"
find / -perm -4000 -type f 2>/dev/null | head -20
echo
echo "Open files (top 20):"
lsof -n 2>/dev/null | head -20
echo

echo "==================== END ============================="

echo "==================== AUTO-UPDATE CHECK ==============="
echo "---- CentOS 7 (yum-cron) ----"
if rpm -q yum-cron >/dev/null 2>&1 || systemctl list-unit-files | grep -q yum-cron.service; then
    echo "Component: yum-cron is installed."
    
    # 检查服务运行状态
    if systemctl is-active --quiet yum-cron; then
        echo "Status: yum-cron service is RUNNING"
    else
        echo "Status: yum-cron service is NOT running"
    fi
    
    # 提取核心配置：看看是只检查、只下载，还是会直接安装更新
    if [ -f /etc/yum/yum-cron.conf ]; then
        echo "Configuration (/etc/yum/yum-cron.conf core settings):"
        grep -E "^(update_cmd|update_messages|download_updates|apply_updates)" /etc/yum/yum-cron.conf
    else
        echo "Configuration file /etc/yum/yum-cron.conf not found."
    fi
else
    echo "Status: yum-cron is NOT installed. Automatic updates are disabled."
fi
echo "==================== END ============================="

} > "$OUTPUT"

echo "Inspection completed. Output file: $OUTPUT"
