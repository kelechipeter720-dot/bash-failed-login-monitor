#!/bin/bash

# ==========================================
#        FAILED LOGIN MONITOR
# ==========================================

echo ""
echo "=========================================="
echo "          FAILED LOGIN MONITOR"
echo "=========================================="

echo ""
echo "[+] Checking SSH authentication logs..."

# Retrieve today's SSH authentication logs
logs=$(journalctl -u ssh --since today --no-pager 2>/dev/null)

# Extract failed password attempts
failed_attempts=$(printf '%s\n' "$logs" | grep -F "Failed password" || true)

# Count failed attempts
total=$(printf '%s\n' "$failed_attempts" | grep -c . || true)

echo ""
echo "=========================================="
echo "Total failed attempts: $total"
echo "=========================================="

# Stop if no failed attempts exist
if [ "$total" -eq 0 ]; then
    echo ""
    echo "[+] No failed login attempts found."
    exit 0
fi

# ==========================================
# DISPLAY FAILED LOGIN DETAILS
# ==========================================

echo ""
echo "[+] Failed login records:"
echo "------------------------------------------"

printf '%s\n' "$failed_attempts"

# ==========================================
# IDENTIFY SUSPICIOUS IP ADDRESSES
# ==========================================

echo ""
echo "=========================================="
echo "          SUSPICIOUS IP ADDRESSES"
echo "=========================================="

ips=$(printf '%s\n' "$failed_attempts" |
    grep -oE 'from [0-9a-fA-F:.]+' |
    awk '{print $2}' |
    sort -u)

if [ -z "$ips" ]; then
    echo "No IP addresses identified."
else
    printf '%s\n' "$ips"
fi

# ==========================================
# IDENTIFY TARGETED USERNAMES
# ==========================================

echo ""
echo "=========================================="
echo "             TARGETED USERNAMES"
echo "=========================================="

users=$(printf '%s\n' "$failed_attempts" |
    sed -nE 's/.*Failed password for (invalid user )?([^ ]+) from .*/\2/p' |
    sort -u)

if [ -z "$users" ]; then
    echo "No usernames identified."
else
    printf '%s\n' "$users"
fi

# ==========================================
# IP GEOLOCATION
# ==========================================

echo ""
echo "=========================================="
echo "          IP GEOLOCATION REPORT"
echo "=========================================="

if ! command -v curl >/dev/null 2>&1; then
    echo "[!] curl is required for IP geolocation."
    exit 1
fi

for ip in $ips; do

    echo ""
    echo "------------------------------------------"
    echo "IP Address: $ip"
    echo "------------------------------------------"

    # Check whether the address is publicly routable
    if ! python3 -c '
import ipaddress, sys
try:
    sys.exit(0 if ipaddress.ip_address(sys.argv[1]).is_global else 1)
except ValueError:
    sys.exit(1)
' "$ip"; then

        echo "Local/private/reserved IP."
        echo "Public geolocation skipped."
        continue
    fi

    # Retrieve geolocation information
    response=$(curl -fsSL --max-time 10 \
        "https://ipwho.is/$ip" 2>/dev/null) || {
        echo "[!] Could not retrieve location information."
        continue
    }

    # Display location information
    printf '%s' "$response" | python3 -c '
import json, sys

try:
    data = json.load(sys.stdin)

    if not data.get("success"):
        print("[!] Geolocation lookup unsuccessful.")
    else:
        print("Country: ", data.get("country", "Unknown"))
        print("Region:  ", data.get("region", "Unknown"))
        print("City:    ", data.get("city", "Unknown"))
        print("ISP:     ", data.get("connection", {}).get("isp", "Unknown"))

except (ValueError, TypeError):
    print("[!] Invalid geolocation response.")
'

done

# ==========================================
# FINAL REPORT
# ==========================================

echo ""
echo "=========================================="
echo "          MONITORING COMPLETED"
echo "=========================================="

echo "Total failed attempts: $total"
echo "Unique suspicious IPs: $(printf '%s\n' "$ips" | grep -c . || true)"
echo "Targeted usernames: $(printf '%s\n' "$users" | grep -c . || true)"

echo ""
echo "[+] Failed login monitoring finished."
