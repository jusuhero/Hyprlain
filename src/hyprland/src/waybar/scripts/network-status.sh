#!/bin/bash
essid=$(nmcli -t -f ACTIVE,SSID dev wifi 2>/dev/null | awk -F: '$1 ~ /^(yes|ja|oui|sí|si)$/ {print $2; exit}')
if [ -z "$essid" ]; then
	essid="No Connection"
fi
printf '%s\n' "$essid"
