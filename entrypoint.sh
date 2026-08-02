#!/bin/bash
# Default to node environment
export NODE_ENV=${NODE_ENV:-production}

# Colors
RED='\033[38;5;196m'
GREEN='\033[38;5;46m'
YELLOW='\033[38;5;226m'
CYAN='\033[38;5;51m'
WHITE='\033[38;5;231m'
GRAY='\033[38;5;244m'
RESET='\033[0m'
BOLD='\033[1m'

# Print ODZRESHOP Banner
clear
echo -e "${WHITE}${BOLD}"
echo "  ___  ____ ______ ____  _____ ____  _   _  ___  ____  "
echo " / _ \|  _ \__  /|  _ \| ____/ ___|| | | |/ _ \|  _ \ "
echo "| | | | | | |/ / | |_) |  _| \___ \| |_| | | | | |_) |"
echo "| |_| | |_| / /_ |  _ <| |___ ___) |  _  | |_| |  __/ "
echo " \___/|____/____||_| \_\_____|____/|_| |_|\___/|_|    "
echo -e "${RESET}"
echo -e "${GRAY} SECURE RUNTIME ENVIRONMENT :: v1.0.0${RESET}"
echo -e "${GRAY}-------------------------------------------------------${RESET}"
echo -e "${RED}/!\ Image ini GRATIS - jangan percaya jika ada yang menjualnya.${RESET}"
echo -e "${YELLOW}Mau bikin server kayak gini? Hubungi ODZRESHOP${RESET}"
echo -e "${GRAY}-------------------------------------------------------${RESET}"

IP_INFO=$(curl -s --max-time 2 ip-api.com/line?fields=query,isp,city,country || echo -e "Unknown\nUnknown\nUnknown\nUnknown")
IP_ADDRESS=$(echo "$IP_INFO" | sed -n 1p)
ISP=$(echo "$IP_INFO" | sed -n 2p)
LOCATION="$(echo "$IP_INFO" | sed -n 3p), $(echo "$IP_INFO" | sed -n 4p)"
OS=$(cat /etc/os-release | grep PRETTY_NAME | cut -d '"' -f 2 || echo "Linux")
KERNEL=$(uname -r)
CPU_MODEL=$(cat /proc/cpuinfo | grep 'model name' | head -1 | awk -F': ' '{print $2}')
CPU_CORES=$(nproc)
UPTIME=$(uptime -p 2>/dev/null || echo "N/A")

echo -e "${GRAY}| ${CYAN}IP / Location ${WHITE}: ${IP_ADDRESS} -- ${LOCATION}"
echo -e "${GRAY}| ${CYAN}ISP           ${WHITE}: ${ISP}"
echo -e "${GRAY}| ${CYAN}OS            ${WHITE}: ${OS}"
echo -e "${GRAY}| ${CYAN}Kernel        ${WHITE}: ${KERNEL}"
echo -e "${GRAY}| ${CYAN}CPU           ${WHITE}: ${CPU_MODEL:-Unknown}"
echo -e "${GRAY}| ${CYAN}CPU Cores     ${WHITE}: ${CPU_CORES} Cores"
echo -e "${GRAY}| ${CYAN}Uptime        ${WHITE}: ${UPTIME}"
echo -e "${GRAY}-------------------------------------------------------${RESET}"

# RAM usage logic
if [ -f /sys/fs/cgroup/memory.current ]; then
    USED_RAM_BYTES=$(cat /sys/fs/cgroup/memory.current)
    USED_RAM=$((USED_RAM_BYTES / 1024 / 1024))
elif [ -f /sys/fs/cgroup/memory/memory.usage_in_bytes ]; then
    USED_RAM_BYTES=$(cat /sys/fs/cgroup/memory/memory.usage_in_bytes)
    USED_RAM=$((USED_RAM_BYTES / 1024 / 1024))
else
    USED_RAM="N/A"
fi

if [[ "$SERVER_MEMORY" != "" && "$SERVER_MEMORY" != "0" ]]; then
    TOTAL_RAM="${SERVER_MEMORY}MB"
else
    TOTAL_RAM="Unlimited"
fi

echo -e "${GRAY}| ${CYAN}RAM           ${WHITE}: ${GREEN}${USED_RAM}MB ${WHITE}/ ${GREEN}${TOTAL_RAM}"
echo -e "${GRAY}-------------------------------------------------------${RESET}"
echo -e "${GREEN}>>> Menjalankan server...${RESET}"
echo -e ""

# Replace Startup Variables
# Usually wings does this, but just in case we are running outside pterodactyl natively
MODIFIED_STARTUP=$(eval echo $(echo ${STARTUP} | sed -e 's/{{/${/g' -e 's/}}/}/g'))

# Run the Server
eval ${MODIFIED_STARTUP}
