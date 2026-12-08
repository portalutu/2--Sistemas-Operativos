#!/bin/bash
trap "echo -e '\e[?25h\e[0m'; clear; exit 0" SIGINT SIGTERM

echo -e "\e[?25l"

draw_bar() {
    local pct=$1 width=20 filled=$(( pct * width / 100 )) empty=$(( width - filled ))
    local bar=""
    for ((i=0; i<filled; i++)); do bar+="█"; done
    for ((i=0; i<empty; i++)); do bar+="░"; done
    echo "$bar"
}

while true; do
    clear
    echo -e "\e[1;36m============================================\e[0m"
    echo -e "\e[1;35m    ⚡ CYBERPUNK SYSTEM MONITOR ⚡\e[0m"
    echo -e "\e[1;36m============================================\e[0m\n"

    # CPU Usage
    cpu=$(top -bn1 | grep "Cpu(s)" | awk '{print $2 + $4}' | cut -d. -f1)
    cpu=${cpu:-0}
    echo -e "\e[1;33mCPU Load:   \e[0m [$(draw_bar $cpu)] $cpu%"

    # Memory Usage
    mem_total=$(free -m | awk '/Mem:/ {print $2}')
    mem_used=$(free -m | awk '/Mem:/ {print $3}')
    mem_pct=$(( mem_used * 100 / mem_total ))
    echo -e "\e[1;32mRAM Usage:  \e[0m [$(draw_bar $mem_pct)] $mem_pct% (${mem_used}MB / ${mem_total}MB)"

    # Disk Usage
    disk_pct=$(df -h / | awk 'NR==2 {print $5}' | tr -d '%')
    echo -e "\e[1;34mDisk Space: \e[0m [$(draw_bar $disk_pct)] $disk_pct%"

    echo -e "\n\e[1;36m--------------------------------------------\e[0m"
    echo -e "\e[1;37m Top Active Processes:\e[0m"
    ps aux --sort=-%cpu | awk 'NR==1 || NR<=6 {printf " \e[33m%-8s\e[0m \e[32m%-8s\e[0m %-6s %-6s %s\n", $1, $2, $3, $4, $11}'

    echo -e "\n\e[1;30mPress [CTRL+C] to exit\e[0m"
    sleep 2
done