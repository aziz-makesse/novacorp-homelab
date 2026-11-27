# Firewall rules

OPNsense on FW01. Default deny on every interface: rules are evaluated top to bottom, first match wins, anything not allowed is dropped. IPv4 only.

## Aliases

| Alias | Content |
|---|---|
| DC01 | 10.10.20.10 |
| WEB01 | 10.10.30.10 |
| ZABBIX | 10.10.20.20 |
| PRIVATE_NETS | 10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16 |
| WEB_PORTS | 80, 443 |
| AD_TCP | 53, 88, 135, 389, 445, 464, 636, 3268, 3269, 49152:65535 |
| AD_UDP | 53, 88, 123, 389, 464 |

"Internet" is written as destination `! PRIVATE_NETS` (Invert Destination): anything that is not a private range.

## LAN_USERS

| Proto | Source | Destination | Port | Purpose |
|---|---|---|---|---|
| UDP | any | any | 67 | DHCP request to the relay |
| ICMP | LAN_USERS net | This Firewall | - | Gateway reachability |
| TCP | LAN_USERS net | DC01 | AD_TCP | Domain logon, LDAP, SMB/GPO |
| UDP | LAN_USERS net | DC01 | AD_UDP | Kerberos, DNS, NTP |
| TCP | LAN_USERS net | ! PRIVATE_NETS | WEB_PORTS | Web browsing, never to internal ranges |
| TCP | LAN_USERS net | WEB01 | 443 | HTTPS to the DMZ site |

The default "allow LAN to any" rules (IPv4 and IPv6) are disabled, not deleted, so the decision stays visible.

## SERVERS

| Proto | Source | Destination | Port | Purpose |
|---|---|---|---|---|
| UDP | DC01 | This Firewall | 67 | DHCP reply to the relay |
| TCP/UDP | DC01 | ! PRIVATE_NETS | 53 | DNS forwarding (single exit point) |
| UDP | DC01 | ! PRIVATE_NETS | 123 | Time sync |
| ICMP, TCP | ZABBIX | WEB01 | 443 | Monitoring of the web server |

## DMZ and MGMT

No rules. WEB01 cannot initiate anything, inward or outward.

## OOB_MGMT

TCP 443 from the admin PC (192.168.56.1) to FW01, and UDP 51820 for WireGuard from the same address.

## VPN (WireGuard group)

Only WEB01 on 443 and the Zabbix web interface on 80. SSH through the tunnel is blocked.
