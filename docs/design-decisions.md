# Design decisions

**Segmentation instead of a flat network.** One infected workstation on a flat network can talk to every server. Here, users, servers, the DMZ and management are separate zones and every flow crosses the firewall, where it is allowed or dropped.

**Default deny, rules written narrowly.** Each rule names a source, a destination and a port, with aliases so rules read like sentences. Users reach the domain controller on Active Directory ports only, the web on 80/443 only (never private ranges), and the web server on 443 only.

**DMZ with no outbound rules.** If WEB01 is compromised it cannot start a connection to the inside or to the Internet.

**DHCP relay.** DC01 serves DHCP for a network it is not on. FW01 relays requests from LAN_USERS, so no DHCP server is needed in the user zone.

**Single DNS exit.** Only DC01 may send DNS to the Internet. Clients resolve through DC01, so there is one place to watch.

**Separate admin account.** Day-to-day work uses a normal account; `adm.aziz` is only for administration.

**OPNsense over iptables or pfSense.** Stateful, web UI, built-in WireGuard and DHCP relay, free. iptables would have meant routing, relay and VPN by hand.

**VPN instead of exposing services.** Remote access goes through one hardened entry point. Split tunnel: the client only sends traffic for WEB01 and Zabbix into the tunnel, and the firewall enforces the same limits independently (two locks).

**Client-generated WireGuard keys.** The private key is created on the client and never leaves it.

**SSH hardening in a drop-in file.** `sshd_config.d/10-durcissement.conf` keeps changes separate from the distribution file and wins because the first value read is used. See [`configs/`](../configs).

**Temporary rules are removed.** Anything opened for a task (for example package installs) is deleted afterwards and the rule list re-checked.
