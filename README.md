#  SentinelX – Linux Threat Detection System

**SentinelX** is a modular, command-line **Linux Intrusion Detection and Active Defense Toolkit** built entirely with Bash scripting. Developed as a group project for **CSE 210: Operating Systems Lab**, it automates the process of monitoring SSH authentication logs, identifying brute-force attacks, filtering trusted IPs, automatically blocking malicious hosts via firewall rules, and generating timestamped security alerts.

##  Table of Contents

* [Problem Statement](#-problem-statement)

* [Key Features](#-key-features)

* [Project Directory Structure](#-project-directory-structure)

* [Prerequisites & Setup](#-prerequisites--setup)

* [How to Run](#-how-to-run)

* [Configuration Guide](#-configuration-guide)

* [Usage & Testing Walkthrough](#-usage--testing-walkthrough)

* [Team Members & Individual Contributions](#-team-members--individual-contributions)

* [Troubleshooting & Limitations](#-troubleshooting--limitations)

##  Problem Statement

Linux servers exposed to networks face continuous automated SSH brute-force login attempts. Manually inspecting thousands of lines inside `/var/log/auth.log` to identify attackers and updating firewall rules in real time is slow and error-prone. **SentinelX** solves this problem by providing an automated, menu-driven security utility that parses failed login attempts, distinguishes real threats from human typos using configurable thresholds and whitelists, and neutralizes attackers immediately.

##  Key Features

*  **SSH Brute-Force & Failed Login Analysis:** Parses authentication logs using `grep`, `awk`, `sed`, `sort`, and `uniq` to extract attacking IP addresses, failed attempt counts, and targeted usernames.

* **Threshold-Based Threat Detection:** Flags IP addresses exceeding the configurable `MAX_ATTEMPTS` threshold while validating proper IPv4 formats via Regular Expressions.

* **Whitelist Protection:** Prevents accidental lockout of system administrators or trusted local networks by cross-checking against `config/whitelist.txt`.

* **Automated Firewall Blocking & Unblocking:** Automatically drops malicious traffic using `iptables` (or logs actions safely in `SIMULATION_MODE` for lab environments without root privileges) and allows manual unblocking.

* **Real-Time Security Alerts & Audit Trail:** Generates color-coded terminal warnings and records every block/unblock event with timestamps in `logs/security_alerts.log`.

* **Built-in Attack Simulator:** Includes a safe log-injection testing module to simulate SSH brute-force attacks during live lab demonstrations.

##  Project Directory Structure

```
SentinelX/
├── sentinelx.sh              # Main controller script & interactive CLI menu
├── config/
│   ├── settings.conf         # Global configuration (thresholds, file paths, mode)
│   ├── whitelist.txt         # List of trusted IPv4 addresses excluded from blocking
│   └── blocked_ips.db        # Persistent database of blocked IPs & timestamps
├── modules/
│   ├── log_analyzer.sh       # Module for parsing SSH logs & attack simulation
│   ├── threat_detector.sh    # Module for IP validation, whitelist & threshold checks
│   └── firewall_alert.sh     # Module for iptables blocking, unblocking & alerts
├── logs/
│   ├── sample_auth.log       # Sample SSH authentication log for offline testing
│   └── security_alerts.log   # Generated audit log of triggered security alerts
└── README.md                 # Project documentation

```

##  Prerequisites & Setup

### System Requirements

* **OS:** Any Linux distribution (Ubuntu, Debian, Kali, Linux Mint, Fedora, or WSL2)

* **Shell:** Bash `4.0+`

* **Standard CLI Utilities:** `grep`, `awk`, `sed`, `sort`, `uniq`, `date`

* **Optional (for live firewall mode):** `iptables` and `sudo` privileges

### Installation Steps

1. **Clone the repository:**

   ```
   git clone https://github.com/<your-username>/SentinelX.git
   cd SentinelX
   
   ```

2. **Grant execute permissions to all scripts:**

   ```
   chmod +x sentinelx.sh modules/*.sh
   
   ```

3. **Verify directory permissions:**
   Ensure the `config/` and `logs/` directories are writable by your user so the database and alert logs can be updated automatically.

##  How to Run

Start the interactive CLI dashboard from the project root directory:

```
./sentinelx.sh

```

> **Note:** If you switch `SIMULATION_MODE="false"` in `config/settings.conf` to apply live `iptables` rules on a real server, run the toolkit with `sudo`:
>
> ```
> sudo ./sentinelx.sh
> 
> ```

##  Configuration Guide

You can customize SentinelX behavior by editing `config/settings.conf`:

| Parameter | Default Value | Description | 
| ----- | ----- | ----- | 
| `LOG_FILE` | `./logs/sample_auth.log` | Path to the SSH log file (`/var/log/auth.log` on production Ubuntu/Debian). | 
| `WHITELIST_FILE` | `./config/whitelist.txt` | Path to the file containing trusted IPs (one IP per line). | 
| `BLOCKED_DB` | `./config/blocked_ips.db` | Local pipe-delimited database storing blocked IP records. | 
| `ALERT_LOG` | `./logs/security_alerts.log` | Output file where timestamped security alerts are saved. | 
| `MAX_ATTEMPTS` | `5` | Number of failed login attempts required to classify an IP as a threat. | 
| `SIMULATION_MODE` | `"true"` | When `"true"`, simulates firewall drops safely without altering host `iptables`. | 

##  Usage & Testing Walkthrough

Once `./sentinelx.sh` is running, you will see an 8-option interactive menu:

1. **Analyze Failed SSH Logins:** Scans `LOG_FILE` and displays a formatted table of all IPs with failed login counts and targeted accounts (`root`, `admin`, `ubuntu`, etc.).

2. **Detect Suspicious IPs & Auto-Block Threats:** Evaluates IPs against `MAX_ATTEMPTS`.

   * *Expected Result with Sample Log:* `45.33.32.156` (6 attempts) and `103.45.12.88` (5 attempts) are automatically blocked; `185.220.101.4` (2 attempts) is marked as Warning; `192.168.1.1` (5 attempts) is skipped because it is in `whitelist.txt`.

3. **View Blocked IPs Database:** Displays all currently blocked IPs along with attempt counts, timestamps, and blocking method.

4. **Unblock an IP Address:** Prompts for an IPv4 address, validates it, removes it from `blocked_ips.db` (and `iptables` if live mode is active), and logs the action.

5. **Add IP to Whitelist:** Validates and appends a trusted IP address to `config/whitelist.txt`.

6. **View Security Alert Logs:** Displays the 15 most recent security alerts from `logs/security_alerts.log`.

7. **Simulate Brute-Force Attack:** Appends 6 simulated failed SSH login entries from a custom or random attacker IP into `LOG_FILE` so you can immediately test Option `2`.

8. **Exit SentinelX:** Safely exits the application.

##  Team Members & Individual Contributions

| \# | Name | Student ID | Role & Assigned Module | Key Contributions | 
| ----- | ----- | ----- | ----- | ----- | 
| 1 | \[ Mahim Bin Mazid \] | \[20255103023\] | **Team Leader** – Core Architecture & CLI (`sentinelx.sh`) | Main menu-driven dashboard, configuration loader (`settings.conf`), input validation, and module integration. | 
| 2 | \[Md. Abdullah Al Mamun Talukder \] | \[20255103018\] | **Log Analysis Specialist** (`modules/log_analyzer.sh`) | SSH `auth.log` parsing using `grep`/`awk`/`sed`, failed login counting, targeted user extraction, and attack simulator. | 
| 3 | \[ Azizul Hakim Shufall \] | \[20255103018\] | **Threat Intelligence & Detection** (`modules/threat_detector.sh`) | IPv4 regex validation, threshold comparison logic, `whitelist.txt` filtering, and suspicious IP classification. | 
| 4 | \[ Udoy Kumar Ghosh \] | \[20255103010\] | **Active Defense & Alerting** (`modules/firewall_alert.sh`) | Automated `iptables` blocking/unblocking, simulation database (`blocked_ips.db`), and timestamped security alerts. | 

##  Troubleshooting & Limitations

* **Using Live System Logs (`/var/log/auth.log`):** Modern systemd-based Linux distributions (e.g., Ubuntu 22.04+/24.04) may store SSH logs in `systemd-journald` rather than `/var/log/auth.log` unless `rsyslog` is installed. To test against live journal logs, export them first using:

  ```
  journalctl -u ssh -u sshd > ./logs/sample_auth.log
  
  ```

* **IPv4 Support:** The current regex validator focuses on IPv4 addresses; IPv6 support can be added in future iterations.

