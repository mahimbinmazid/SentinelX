#!/bin/bash

source ./config/settings.conf
source ./modules/log_analyzer.sh
source ./modules/threat_detector.sh
source ./modules/firewall_alert.sh


mkdir -p ./config ./logs ./modules
touch "$WHITELIST_FILE" "$BLOCKED_DB" "$ALERT_LOG"

show_banner() {
    clear

    echo -e "\e[1;37m       SENTINELX - LINUX THREAT DETECTION SYSTEM\e[0m"
    echo -e "\e[33m    SSH Brute-Force Defense & Log Intelligence Toolkit\e[0m"

    echo "                                                                             "
    echo "Log Source : $LOG_FILE | Threshold: $MAX_ATTEMPTS | Sim Mode: $SIMULATION_MODE"
#
  }

while true; do
    show_banner
    echo "1. Analyze Failed SSH Logins (Log Analysis)"
    echo "2. Detect Suspicious IPs & Auto-Block Threats"
    echo "3. View Blocked IPs Database"
    echo "4. Unblock an IP Address"
    echo "5. Add IP to Whitelist"
    echo "6. View Security Alert Logs"
    echo "7. Simulate Brute-Force Attack (For Testing)"
    echo "8. Exit SentinelX"
    
    read -rp "Select an option [1-8]: " choice

    case "$choice" in
        1)
            analyze_failed_logins
            ;;
        2)
            detect_suspicious_ips
            ;;
        3)
            view_blocked_ips
            ;;
        4)
            unblock_ip
            ;;
        5)
            add_to_whitelist
            ;;
        6)
            view_alert_logs
            ;;
        7)
            read -rp "Enter attacker IP to simulate (or press Enter for random): " sim_ip
            simulate_brute_force_attack "$sim_ip"
            ;;
        8)
            echo -e "\e[32mExiting SentinelX. Stay secure!\e[0m"
            exit 0
            ;;
        *)
            echo -e "\e[31m[INVALID INPUT] Please enter a number between 1 and 8.\e[0m"
            ;;
    esac

    echo ""
    read -rp "Press [Enter] key to return to main menu..."
done
