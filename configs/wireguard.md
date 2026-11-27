# WireGuard (no keys)

**FW01 (instance `vpn-novacorp`)**

- Interface wg0, listen port UDP 51820, tunnel address 10.10.50.1/24
- Peer `pc-aziz`, allowed IPs 10.10.50.2/32

**Client**

```ini
[Interface]
PrivateKey = <generated on the client, never shared>
Address = 10.10.50.2/32

[Peer]
PublicKey = <FW01 public key>
AllowedIPs = 10.10.30.10/32, 10.10.20.20/32
Endpoint = 192.168.56.2:51820
PersistentKeepalive = 25
```

`AllowedIPs` limits what the client sends into the tunnel; the firewall rules on FW01 limit what the tunnel can reach.
