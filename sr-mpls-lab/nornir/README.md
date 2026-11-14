# SR-MPLS L3VPN read-only Nornir checks

Tested syntax with Python compilation. No live Cisco session was available.

## Offline (Ubuntu OrbStack `netlab` terminal)

```bash
cd /Users/scottb71/network-labs/sr-mpls-lab/nornir
source ~/.venvs/network-labs/bin/activate
python -m pip install nornir nornir-netmiko nornir-utils
python check_live.py --dry-run
```

## Next reservation

1. Restore/rebuild CML and give PE1/P1/PE2 reachable management IPs plus SSH credentials. Existing routed core interfaces do **not** offer externally reachable management access.
2. Replace `192.0.2.11`–`192.0.2.13` in `inventory/hosts.yaml` with *verified* management IPs. Never store real passwords in Git.
3. In the same Ubuntu terminal, run `python check_live.py --live`. This is read-only except for the sourced ping probe.
4. The script prints PASS/FAIL against expected IOS XE text. These text checks are useful but not a substitute for packet capture or structured output verification. The VPN label number is learned dynamically and is not fixed.
