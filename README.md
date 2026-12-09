# Failed Login Monitor – Bash Security Automation

## Overview

Failed Login Monitor is a Bash-based security monitoring tool designed to analyze SSH authentication logs and identify failed login attempts.

The project automates the process of reviewing authentication logs, counting failed attempts, identifying suspicious IP addresses, and extracting targeted usernames.

It also integrates an IP geolocation API to retrieve geographical information for publicly routable IP addresses.

## Features

- **SSH Log Monitoring:** Reads SSH authentication logs using `journalctl`.
- **Failed Login Detection:** Identifies unsuccessful SSH password attempts.
- **Attempt Counter:** Calculates the total number of failed login attempts.
- **IP Address Extraction:** Identifies source IP addresses associated with failed attempts.
- **Username Identification:** Extracts usernames targeted during login attempts.
- **IP Geolocation:** Retrieves available country, region, city and ISP information for public IP addresses.
- **Error Handling:** Handles missing attempts and unsuccessful geolocation requests.

## Technologies Used

- Kali Linux
- Bash
- Linux system logs (`journalctl`)
- grep, sed, awk and sort
- Python 3
- curl
- IPWHOIS API

## Requirements

- Linux system with SSH authentication logging.
- Bash.
- Python 3.
- curl.
- Internet connection for IP geolocation.

## Installation and Usage

Clone the repository:

```bash
git clone https://github.com/YOUR_USERNAME/bash-failed-login-monitor.git
```

Enter the project directory:

```bash
cd bash-failed-login-monitor
```

Make the script executable:

```bash
chmod +x login_monitor.sh
```

Run the monitor:

```bash
./login_monitor.sh
```

## How It Works

1. The script retrieves SSH authentication logs.
2. It filters unsuccessful password attempts.
3. It counts the detected failed attempts.
4. It extracts suspicious source IP addresses.
5. It identifies targeted usernames.
6. It checks whether extracted IP addresses are publicly routable.
7. It retrieves available geolocation information for eligible public IP addresses.

## Testing

The script was tested in a Kali Linux virtual machine using locally generated SSH authentication failures.

The test confirmed:
- Failed login detection.
- Total attempt counting.
- IP address extraction.
- Username identification.
- Correct handling of local loopback addresses.

Public IP geolocation requires a separate test with a publicly routable IP address.

## Disclaimer

This project is intended for educational purposes and authorized security monitoring. IP geolocation provides approximate network location information and does not identify an individual's exact physical location.

## Author

Cybersecurity Student | Bash Automation | Security Monitoring
