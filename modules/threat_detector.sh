
#!/bin/bash

is_valid_ip() {
    local ip="$1"
    local regex='^([0-9]{1,3}\.){3}[0-9]{1,3}$'

    if [[ "$ip" =~ $regex ]]; then
        IFS='.' read -r -a octets <<< "$ip"
        for octet in "${octets[@]}"; do
            if ((10#$octet > 255)); then
                return 1
            fi
        done
        return 0
    fi
    return 1
}

is_whitelisted() {
    local ip="$1"
    [[ -f "$WHITELIST_FILE" ]] &&
        grep -Fxq "$ip" "$WHITELIST_FILE"
}

detect_suspicious_ips() {
    if [[ ! -f "$LOG_FILE" ]]; then
        echo "[ERROR] Log file missing!"
        return 1
    fi


    echo "       SUSPICIOUS IP & BRUTE-FORCE DETECTION"
    echo "       Threshold: >= $MAX_ATTEMPTS failed attempts"


    local ip_counts
    ip_counts=$(grep "Failed password" "$LOG_FILE" |
        awk '{for(i=1;i<=NF;i++) if($i=="from") print $(i+1)}' |
        sort | uniq -c | sort -nr)

    local threat_found=0

    while read -r count ip; do
        [[ -z "$ip" ]] && continue

        if ! is_valid_ip "$ip"; then
            continue
        fi

        if is_whitelisted "$ip"; then
            echo "[SAFE - WHITELISTED] IP: $ip ($count attempts)"
            continue
        fi

        if (( count >= MAX_ATTEMPTS )); then
            threat_found=1
            echo "[CRITICAL THREAT] IP: $ip | Attempts: $count"
            block_malicious_ip "$ip" "$count"
        else
            echo "[WARNING] IP: $ip | Attempts: $count"
        fi
    done <<< "$ip_counts"

    if (( threat_found == 0 )); then
        echo "[CLEAN] No new critical threats."
    fi

    
}

add_to_whitelist() {
    read -rp "Enter IP address to whitelist: " new_ip

    if ! is_valid_ip "$new_ip"; then
        echo "[ERROR] Invalid IPv4 format!"
        return 1
    fi

    if is_whitelisted "$new_ip"; then
        echo "[INFO] IP already in whitelist."
    else
        echo "$new_ip" >> "$WHITELIST_FILE"
        echo "[SUCCESS] IP added to whitelist."
    fi
}
