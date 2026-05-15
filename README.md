# Custom Linux Incident Response Triage Tool (Bash)

## 🛠️ Project Overview
When a Linux asset is potentially compromised, an incident responder must rapidly gather volatile evidence (network states, memory process strings, and persistence mechanisms) before an attacker can clear logs or shut down the host. 

This repository contains a modular, lightweight **Live Response Forensic Tool (`linux_triage.sh`)** developed natively on Parrot OS. The script automates host triage by collecting critical diagnostic snapshots and aggregating them into a compressed case directory ready for forensic review.

## 📊 Forensic Data Schema Collected
The script sequentially targets and preserves the following endpoint layers:
* **Network Posture (`samples/network_connections.txt`):** Captures listening ports and raw socket connections (`ss -tulpn`) to trace unauthorized backdoor beacons.
* **Process Lineage (`samples/process_tree.txt`):** Generates full parent-child execution paths (`ps auxf`) to expose malicious masquerading or hidden binary forks.
* **Persistence Audits (`samples/enabled_services.txt`):** Aggregates enabled systemd configurations and cron locations to detect persistent malware access hooks.
* **Identity Infrastructure (`samples/logged_in_users.txt`):** Extractions of current login maps (`w`) and localized authentication records.

## 🚀 Deployment Instructions
Execute the script with root privileges to ensure access to protected system logs:
```bash
chmod +x linux_triage.sh
sudo ./linux_triage.sh
