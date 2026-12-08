# LAB-01: Expected Telemetry & Investigation Queries

## 1. Firewall (`nftables`)
- Allowed port 80: `BANKSOC-ALLOW: wan-to-dmz-http ... SRC=10.0.0.10 DST=10.10.10.10 ... DPT=80`
- Blocked ports (e.g. 22, 445, 3389): `BANKSOC-DROP: forward ... SRC=10.0.0.10 DST=10.10.10.10 ... DPT=...`

## 2. Suricata (`eve.json`)
- `alert.signature_id`: `9000101` (`BANKSOC LAB-01 Nmap TCP SYN Port Scan against DMZ`)
- `alert.signature_id`: `9000102` (`BANKSOC LAB-01 Nmap Service Version / NSE HTTP Probe`)

## 3. Zeek (`conn.log`, `http.log`)
- `conn.log`: multiple connections from `10.0.0.10` to `10.10.10.10` with `conn_state: "S0"` or `"REJ"` on closed/filtered ports, and `"SF"` on port `80`.

## 4. Wazuh Alerts
- Rule `100102` (multiple `BANKSOC-DROP` events from `10.0.0.10`)
- Rule `100501` (Suricata Nmap scan correlated alert)

## 5. `tshark` / Wireshark Filter
```text
ip.src == 10.0.0.10 && ip.dst == 10.10.10.10 && tcp.flags.syn == 1 && tcp.flags.ack == 0
```
