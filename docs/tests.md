# What was tested

Each control was checked in both directions: the allowed flow works, the forbidden one fails.

| Check | Result |
|---|---|
| PC01 to WEB01 on 443 | Works |
| PC01 to WEB01 on 80 | Blocked |
| WEB01 to DC01 (curl, 5 s timeout) | Times out, DMZ is isolated |
| PC01 domain logon, GPOs applied (`gpresult`) | Works |
| Repeated bad passwords on a domain account | Account locks out (event 4740), failures visible (4771) |
| Zabbix: stop a monitored service | Problem raised, then resolved when restarted |
| VPN client to WEB01:443 and Zabbix:80 | Works |
| VPN client to SSH (22) | Blocked |
| SSH as root on both Debian servers | Refused |
| Unattended upgrades | Enabled on both servers |

Screenshots for most of these are in [`img/`](img) and referenced from the README.
