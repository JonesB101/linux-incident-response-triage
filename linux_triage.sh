#!/bin/bash
# ==============================================================================
# Script Name: linux_triage.sh
# Description: Automated Live Response Forensics & Incident Triage Tool
# Author: Brandon M. Jones
# Usage: sudo ./linux_triage.sh
# ==============================================================================

# Ensure script is run as root to collect privileged forensic logs
if [ "$EUID" -ne 0 ]; then
  echo "[-] Error: Please run this triage script with sudo."
  exit 1
fi

# Establish a timestamped output structure
CASE_ID="CASE_$(date +%Y%m%d_%H%M%S)"
OUTPUT_DIR="./triage_outputs/$CASE_ID"
mkdir -p "$OUTPUT_DIR"

echo "[+] Initializing Live Response Triage: $CASE_ID"
echo "======================================================"

# 1. Capture Volatile Network Telemetry
echo "[+] Gathering active network connections and sockets..."
ss -tulpn > "$OUTPUT_DIR/network_connections.txt"
ip addr show > "$OUTPUT_DIR/network_interfaces.txt"

# 2. Capture Live Process Architecture
echo "[+] Mapping process lineage and active trees..."
ps auxf > "$OUTPUT_DIR/process_tree.txt"

# 3. Audit Persistence Mechanisms (Cron jobs & System Services)
echo "[+] Harvesting system persistence mechanisms..."
crontab -l > "$OUTPUT_DIR/cron_root.txt" 2>/dev/null
ls -la /etc/cron* > "$OUTPUT_DIR/cron_directories.txt"
systemctl list-unit-files --type=service | grep enabled > "$OUTPUT_DIR/enabled_services.txt"

# 4. Extract Volatile User and Authentication States
echo "[+] Collecting current user sessions and auth tracking..."
w > "$OUTPUT_DIR/logged_in_users.txt"

if command -v last &> /dev/null; then
  last -a > "$OUTPUT_DIR/login_history.txt"
else
  echo "[!] 'last' command not found. Skipping binary login history collection." > "$OUTPUT_DIR/login_history_NOT_FOUND.txt"
fi

tail -n 200 /var/log/auth.log > "$OUTPUT_DIR/recent_auth_logs.txt" 2>/dev/null

# 5. Compress and Package Forensic Evidence for Extraction
echo "======================================================"
echo "[+] Packaging evidence directory into a secure archive..."
tar -czf "./triage_outputs/$CASE_ID.tar.gz" -C "./triage_outputs" "$CASE_ID"

echo "[+] Success! Forensic archive generated: ./triage_outputs/$CASE_ID.tar.gz"
