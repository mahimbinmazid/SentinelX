#!/bin/bash


analyze_failed_logins() {
    if [[ ! -f "$LOG_FILE" ]]; then
        echo -e "\e[31m[ERROR] Log file not found at: $LOG_FILE\e[0m"
        return 1
    fi


    echo "         FAILED SSH LOGIN ANALYSIS REPORT"

    printf "%-18s %-15s %-20s\n" "IP Address" "Failed Count" "Targeted Users"



    local ip_counts
    ip_counts=$(grep "Failed password" "$LOG_FILE" | awk '{for(i=1;i<=NF;i++) if($i=="from") print $(i+1)}' | sort | uniq -c | sort -nr)

    if [[ -z "$ip_counts" ]]; then
        echo "No failed SSH login attempts found."
        return 0
    fi

    while read -r count ip; do

        local users
        users=$(grep "Failed password" "$LOG_FILE" | grep "$ip" | awk '{
            for(i=1;i<=NF;i++) {
                if($i=="for") {
                    if($(i+1)=="invalid" && $(i+2)=="user") print $(i+3);
                    else print $(i+1);
                }
            }
        }' | sort -u | tr '\n' ',' | sed 's/,$//')

        printf "%-18s %-15s %-20s\n" "$ip" "$count" "$users"
    done <<< "$ip_counts"
    
}

simulate_brute_force_attack() {
    local fake_ip="$1"
    if [[ -z "$fake_ip" ]]; then
        fake_ip="172.16.254.$((RANDOM % 250 + 1))"
    fi

    echo -e "\e[33m[SIMULATION] Generating 6 failed SSH attempts from $fake_ip...\e[0m"
    for i in {1..6}; do
        echo "$(date '+%b %d %H:%M:%S') server sshd[9999]: Failed password for root from $fake_ip port 54321 ssh2" >> "$LOG_FILE"
    done
    echo -e "\e[32m[SUCCESS] Simulated attack logs appended to $LOG_FILE\e[0m"
}
