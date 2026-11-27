#!/usr/bin/env python3

import json
import os
import sys
import warnings

import requests
from urllib3.exceptions import InsecureRequestWarning

warnings.simplefilter("ignore", InsecureRequestWarning)

ICINGA2_API_URL = os.getenv("ICINGA2_API_URL")
ICINGA2_API_USER = os.getenv("ICINGA2_API_USER")
ICINGA2_API_PASSWORD = os.getenv("ICINGA2_API_PASSWORD")

HEADERS = {
    "Accept": "application/json",
    "X-HTTP-Method-Override": "GET",
}


def missing_env():
    return json.dumps(
        {
            "text": "󰀪 Not initialized",
            "tooltip": "Missing environment variables for Icinga2 API",
            "class": "icinga2-alerts",
        }
    )


def get_icinga2_alerts():
    response_hosts = requests.get(
        f"{ICINGA2_API_URL}/objects/hosts",
        headers=HEADERS,
        auth=(ICINGA2_API_USER, ICINGA2_API_PASSWORD),
        verify=False,
        timeout=5,
    )
    response_services = requests.get(
        f"{ICINGA2_API_URL}/objects/services",
        headers=HEADERS,
        auth=(ICINGA2_API_USER, ICINGA2_API_PASSWORD),
        verify=False,
        timeout=5,
    )
    response_hosts.raise_for_status()
    response_services.raise_for_status()

    error_states = 0
    warning_states = 0
    details = []

    for service in response_services.json()["results"]:
        state = service["attrs"]["state"]
        if state == 2:
            error_states += 1
            severity = "Critical"
        elif state == 1:
            warning_states += 1
            severity = "Warning"
        else:
            continue
        details.append(
            {
                "name": service["name"],
                "severity": severity,
                "last_check": service["attrs"]["last_check_result"]["output"],
            }
        )

    for host in response_hosts.json()["results"]:
        state = host["attrs"]["state"]
        if state == 2:
            error_states += 1
            severity = "Critical"
        elif state == 1:
            warning_states += 1
            severity = "Warning"
        else:
            continue
        details.append(
            {
                "name": host["name"],
                "severity": severity,
                "last_check": host["attrs"]["last_check_result"]["output"],
            }
        )

    return error_states, warning_states, details


def generate_waybar_output(error_states, warning_states, details):
    if error_states is None and warning_states is None:
        return {
            "text": "󰀪 Not initialized",
            "tooltip": f"Icinga2 API unreachable: {details}",
            "class": "icinga2-alerts",
        }

    tooltip = "\n".join(
        f"{detail['severity']}: {detail['name']} - {detail['last_check']}"
        for detail in details
    )
    return {
        "text": f"󱗗 {error_states} 󰀪 {warning_states}",
        "tooltip": tooltip.strip(),
        "class": "icinga2-alerts" if error_states or warning_states else "",
    }


def main():
    if not all([ICINGA2_API_USER, ICINGA2_API_PASSWORD, ICINGA2_API_URL]):
        print(missing_env(), flush=True)
        return 0

    try:
        error_states, warning_states, details = get_icinga2_alerts()
    except Exception as exc:
        error_states, warning_states, details = None, None, str(exc)

    print(json.dumps(generate_waybar_output(error_states, warning_states, details)), flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
