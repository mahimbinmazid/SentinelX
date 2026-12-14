
#!/bin/bash


send_security_alert() {
    local ip="$1"
    local attempts="$2"
    local action="$3"
    local timestamp
    timestamp=$(date '+%Y-%m-%d %H:%M:%S')

    echo "[$timestamp] ALERT: IP=$ip | Failed_Attempts=$attempts | Action=$action" >> "$ALERT_LOG"

    echo "[SECURITY ALERT] $ip has been blocked!"
}

block_malicious_ip() {
    local ip="$1"
    local attempts="$2"

    if [[ -f "$BLOCKED_DB" ]] && grep -Fq "$ip|" "$BLOCKED_DB"; then
        echo "[INFO] IP $ip is already recorded."
        return 0
    fi

    if [[ "$SIMULATION_MODE" == "true" ]]; then
        echo "$ip|$attempts|$(date '+%Y-%m-%d %H:%M:%S')|SIMULATED_DROP" >> "$BLOCKED_DB"
        send_security_alert "$ip" "$attempts" "BLOCKED (Simulation Mode)"
    else
        echo "[ERROR] Real firewall mode is disabled in this lab version."
        return 1
    fi
}

view_blocked_ips() {

    echo "CURRENTLY BLOCKED IP LIST"


    if [[ ! -s "$BLOCKED_DB" ]]; then
        echo "No IPs are currently blocked."
        return 0
    fi

    printf "%-18s %-10s %-22s %-15s\n" "Blocked IP" "Attempts" "Timestamp" "Method"

    while IFS='|' read -r ip attempts ts method; do
        printf "%-18s %-10s %-22s %-15s\n" "$ip" "$attempts" "$ts" "$method"
    done < "$BLOCKED_DB"


}

unblock_ip() {
    read -rp "Enter IP address to unblock: " target_ip

    if ! is_valid_ip "$target_ip"; then
        echo "[ERROR] Invalid IPv4 address!"
        return 1
    fi

    if [[ ! -f "$BLOCKED_DB" ]] || ! grep -Fq "$target_ip|" "$BLOCKED_DB"; then
        echo "[INFO] IP not found."
        return 0
    fi

    grep -Fv "$target_ip|" "$BLOCKED_DB" > "${BLOCKED_DB}.tmp"
    mv "${BLOCKED_DB}.tmp" "$BLOCKED_DB"

    echo "[$(date '+%Y-%m-%d %H:%M:%S')] INFO: IP=$target_ip manually UNBLOCKED." >> "$ALERT_LOG"

    echo "[SUCCESS] IP $target_ip has been unblocked."
}

view_alert_logs() {

    echo "RECENT SECURITY ALERTS"


    if [[ ! -s "$ALERT_LOG" ]]; then
        echo "No security alerts recorded yet."
    else
        tail -n 15 "$ALERT_LOG"
    fi

   
}
