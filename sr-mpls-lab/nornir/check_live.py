"""Read-only SR-MPLS/L3VPN validation using Nornir and Netmiko.

From this directory:
    python check_live.py --dry-run  # no SSH needed
    python check_live.py --live     # needs reachable CML management SSH
"""

import argparse
import ipaddress
import re
from getpass import getpass

# Expected output patterns reflect our known-good CAT8000V IOS XE 17.15 lab.
# Label 17 is allocated dynamically; we validate *a* remote VPN service label.
CHECKS = {
    "PE1": [
        ("IS-IS neighbor P1 UP", "show isis neighbors", r"(?m)^P1\s+L2\s+\S+\s+\S+\s+UP\b"),
        ("SR-MPLS enabled", "show isis segment-routing", r"SR State:SR_ENABLED"),
        ("SR label to PE2", "show mpls forwarding-table", r"(?m)^16103\s+16103\s+10\.255\.0\.3/32"),
        ("VPNv4 BGP PE2 established", "show bgp vpnv4 unicast all summary", r"(?m)^10\.255\.0\.3\s+4\s+65000\s+.*\s\d+\s*$"),
        ("VPN label received", "show bgp vpnv4 unicast all labels", r"192\.168\.20\.1/32\s+10\.255\.0\.3\s+(?:nolabel|\d+)/\d+"),
        ("Remote customer route", "show ip route vrf CUSTOMER_A", r"(?m)^B\s+192\.168\.20\.1\s+\["),
        ("Customer VPN ping 5/5", "ping vrf CUSTOMER_A 192.168.20.1 source 192.168.10.1 repeat 5", r"Success rate is 100 percent \(5/5\)"),
    ],
    "P1": [
        ("IS-IS neighbor PE1 UP", "show isis neighbors", r"(?m)^PE1\s+L2\s+\S+\s+\S+\s+UP\b"),
        ("IS-IS neighbor PE2 UP", "show isis neighbors", r"(?m)^PE2\s+L2\s+\S+\s+\S+\s+UP\b"),
        ("SR-MPLS enabled", "show isis segment-routing", r"SR State:SR_ENABLED"),
        ("PHP toward PE1", "show mpls forwarding-table", r"(?m)^16101\s+Pop Label\s+10\.255\.0\.1/32"),
        ("PHP toward PE2", "show mpls forwarding-table", r"(?m)^16103\s+Pop Label\s+10\.255\.0\.3/32"),
    ],
    "PE2": [
        ("IS-IS neighbor P1 UP", "show isis neighbors", r"(?m)^P1\s+L2\s+\S+\s+\S+\s+UP\b"),
        ("SR-MPLS enabled", "show isis segment-routing", r"SR State:SR_ENABLED"),
        ("SR label to PE1", "show mpls forwarding-table", r"(?m)^16101\s+16101\s+10\.255\.0\.1/32"),
        ("VPNv4 BGP PE1 established", "show bgp vpnv4 unicast all summary", r"(?m)^10\.255\.0\.1\s+4\s+65000\s+.*\s\d+\s*$"),
        ("VPN label received", "show bgp vpnv4 unicast all labels", r"192\.168\.10\.1/32\s+10\.255\.0\.1\s+(?:nolabel|\d+)/\d+"),
        ("Remote customer route", "show ip route vrf CUSTOMER_A", r"(?m)^B\s+192\.168\.10\.1\s+\["),
    ],
}


def inspect_router(task):
    """Nornir runs this task on each router concurrently; Netmiko runs CLI commands."""
    from nornir.core.task import Result
    from nornir_netmiko.tasks import netmiko_send_command

    outcomes = []
    # Deduplicate commands (e.g., P1's show isis neighbors) per host.
    cached = {}
    for title, command, pattern in CHECKS[task.host.name]:
        if command not in cached:
            # Capture nested task failure/SSH exceptions as Nornir failures.
            nested = task.run(task=netmiko_send_command, name=command, command_string=command)
            cached[command] = str(nested[0].result)
        output = cached[command]
        ok = ("% Invalid input" not in output
              and "% Unrecognized command" not in output
              and re.search(pattern, output) is not None)
        outcomes.append((title, ok, command, output))
    return Result(host=task.host, result=outcomes)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--dry-run", action="store_true", help="Print inventory and checks; no SSH")
    mode.add_argument("--live", action="store_true", help="Perform live network tests")
    args = parser.parse_args()

    from nornir import InitNornir

    nr = InitNornir(config_file="config.yaml")
    if set(nr.inventory.hosts) != set(CHECKS):
        parser.error("Inventory must contain exactly PE1, P1 and PE2")

    for name, host in nr.inventory.hosts.items():
        if args.dry_run:
            print(f"\n{name} management={host.hostname}")
            for title, command, _ in CHECKS[name]:
                print(f"  {title}: {command}")
        else:
            try:
                address = ipaddress.ip_address(host.hostname)
            except ValueError:
                parser.error(f"{name}: set a valid management IP in inventory/hosts.yaml")
            if address in ipaddress.ip_network("192.0.2.0/24"):
                parser.error(f"{name}: replace placeholder {address} in inventory/hosts.yaml")

    if args.dry_run:
        print("\nDRY RUN COMPLETE: no devices contacted, no protocol state verified.")
        return

    password = getpass("Cisco lab SSH password: ")
    for host in nr.inventory.hosts.values():
        host.password = password

    results = nr.run(task=inspect_router, name="SR-MPLS live validation")
    failures = 0
    for name in ("PE1", "P1", "PE2"):
        result = results[name]
        print(f"\n{name}")
        if result.failed:
            print("  FAIL: SSH or CLI task error")
            for item in result:
                if item.failed:
                    print(f"    {item.name}: {item.exception or item.result}")
            failures += 1
            continue
        for title, ok, command, output in result[-1].result:
            print(f"  {'PASS' if ok else 'FAIL'}: {title}")
            if not ok:
                failures += 1
                print(f"    Command: {command}\n    Output:\n{output}")

    if failures:
        raise SystemExit(f"\n{failures} check(s) failed")
    print("\nALL LIVE VALIDATION CHECKS PASSED")


if __name__ == "__main__":
    main()
