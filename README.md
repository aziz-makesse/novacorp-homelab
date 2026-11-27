# NovaCorp home lab

A small fictional company (`novacorp.local`) built in VirtualBox: firewall segmentation, Active Directory, a DMZ, monitoring, a VPN, and basic server hardening. Everything runs on one PC.

## Network

| Zone | Subnet | Hosts |
|---|---|---|
| LAN_USERS | 10.10.10.0/24 | PC01 (Windows 11, domain-joined) |
| SERVERS | 10.10.20.0/24 | DC01 (AD, DNS, DHCP), SRV-LNX01 (Zabbix) |
| DMZ | 10.10.30.0/24 | WEB01 (Nginx, HTTPS) |
| OOB_MGMT | 192.168.56.0/24 | Admin PC to firewall |
| VPN | 10.10.50.0/24 | WireGuard clients |

FW01 runs OPNsense and routes between all zones. Windows Server 2022 for DC01, Debian 13 for the Linux machines.

![Network diagram](docs/img/architecture.svg)

![FW01 console](docs/img/fw-console-menu-interfaces.png)

## Firewall

Default deny. Only the flows below are allowed.

| From | To | Allowed |
|---|---|---|
| LAN_USERS | DC01 | Active Directory ports |
| LAN_USERS | Internet | 80/443 only, never to private ranges |
| LAN_USERS | WEB01 | 443 |
| DC01 | Internet | DNS and NTP only |
| Zabbix | WEB01 | ICMP, 443 |
| DMZ | anywhere | nothing |
| Admin PC | FW01 | 443 (web UI) |

DHCP for LAN_USERS is served by DC01 through a DHCP relay on FW01. Full rule tables: [docs/firewall-rules.md](docs/firewall-rules.md).

<p><img src="docs/img/fw-regles-lan-final.webp" width="49%"> <img src="docs/img/fw-regles-servers-lan.webp" width="49%"></p>

## Active Directory

Domain `novacorp.local` with five departments (one OU and one security group each), ten users, and a separate admin account for day-to-day administration. Created with [`scripts/03-ad-structure.ps1`](scripts/03-ad-structure.ps1).

DHCP scope 10.10.10.100 to 10.10.10.200, handing out the gateway (10.10.10.1), DNS (DC01) and the domain name.

Four GPOs: password policy (12 characters, 90 days, lockout after 5 failures for 15 minutes), screen lock, USB storage blocked for Finance, and advanced audit policy (events 4740 and 4771 for lockouts and Kerberos failures).

<p><img src="docs/img/dc01-ad-ou-novacorp.png" width="32%"> <img src="docs/img/dc01-dns-zone-novacorp-local.png" width="32%"> <img src="docs/img/dc01-dhcp-scope-options.png" width="32%"></p>

## DMZ

WEB01 serves a page over HTTPS (self-signed certificate). Users can reach port 443 only. Nothing can leave the DMZ, so a compromised web server cannot reach the inside.

<p><img src="docs/img/web01-pc01-test-ports-443-80.png" width="49%"> <img src="docs/img/web01-dmz-isole-timeout.png" width="49%"></p>

## Monitoring

Zabbix 7.0 (PostgreSQL, Apache) on SRV-LNX01 monitors DC01, WEB01 and itself: ping, plus a DNS service check on DC01. Alerts were tested by stopping the service and watching the problem open and resolve.

<p><img src="docs/img/zabbix-monitoring-hosts-trois.webp" width="32%"> <img src="docs/img/zabbix-alerte-web01-injoignable.webp" width="32%"> <img src="docs/img/zabbix-alerte-web01-resolue.webp" width="32%"></p>

## VPN

WireGuard on FW01, UDP 51820, opened only from the admin PC. The client is split-tunnel and can reach WEB01 on 443 and the Zabbix web interface on 80, nothing else. SSH through the tunnel is blocked.

<p><img src="docs/img/fw-regles-wireguard-groupe.webp" width="49%"> <img src="docs/img/vpn-tunnel-actif-handshake.png" width="49%"></p>
<p><img src="docs/img/vpn-test-netconnection.png" width="49%"> <img src="docs/img/vpn-test-blocage-ssh.png" width="49%"></p>

## Hardening and backups

SSH on both Debian servers, in `/etc/ssh/sshd_config.d/10-durcissement.conf`:

| Setting | Before | After |
|---|---|---|
| PermitRootLogin | without-password | no |
| AllowUsers | any | adminweb |
| MaxAuthTries | 6 | 3 |
| LoginGraceTime | 120 | 30 |
| X11Forwarding | yes | no |

`unattended-upgrades` is enabled on both. The OPNsense config is exported to XML and every VM has a VirtualBox snapshot.

<p><img src="docs/img/srvlnx01-ssh-test-root-refuse.png" width="49%"> <img src="docs/img/vbox-snapshots-5-vm.png" width="49%"></p>

## Repository

- [`docs/design-decisions.md`](docs/design-decisions.md): why the network is built this way
- [`docs/firewall-rules.md`](docs/firewall-rules.md): aliases and rules per zone
- [`docs/tests.md`](docs/tests.md): what was tested and the results
- [`configs/`](configs): SSH hardening file and WireGuard settings (no keys)
- [`scripts/`](scripts): VM creation scripts (VBoxManage) and the AD setup

Lab credentials, ISOs, VM disks and config backups are not included.
