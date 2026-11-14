"""Offline checks for Cisco CML SR-MPLS/L3VPN YAML and Git configurations.

Run from the checked-out network-labs project with PyYAML installed.
This validates saved configuration, NOT live protocol or data-plane state.
"""

from pathlib import Path
import sys
import yaml

ROOT = Path(__file__).resolve().parents[1]
BACKUP = ROOT / "backups" / "SR-MPLS_Lab_L3VPN.yaml"

if not BACKUP.is_file():
    sys.exit(f"Backup missing: {BACKUP}")

lab = yaml.safe_load(BACKUP.read_text())
nodes = {node["label"]: node for node in lab["nodes"]}

common = [
    "license boot level network-advantage",
    "router isis 1",
    "segment-routing mpls",
    "segment-routing prefix-sid-map advertise-local",
]
required_by_router = {
    "PE1": [
        "hostname PE1",
        "10.255.0.1/32 index 101 range 1",
        "rd 65000:1",
        "route-target import 65000:100",
        "route-target export 65000:100",
        "neighbor 10.255.0.3 remote-as 65000",
        "192.168.10.1 255.255.255.255",
        "address-family ipv4 vrf CUSTOMER_A",
        "redistribute connected",
    ],
    "P1": [
        "hostname P1",
        "10.255.0.2/32 index 102 range 1",
        "10.0.12.2 255.255.255.252",
        "10.0.23.1 255.255.255.252",
    ],
    "PE2": [
        "hostname PE2",
        "10.255.0.3/32 index 103 range 1",
        "rd 65000:2",
        "route-target import 65000:100",
        "route-target export 65000:100",
        "neighbor 10.255.0.1 remote-as 65000",
        "192.168.20.1 255.255.255.255",
        "address-family ipv4 vrf CUSTOMER_A",
        "redistribute connected",
    ],
}

errors = []
for name, expected in required_by_router.items():
    node = nodes.get(name)
    if node is None:
        errors.append(f"{name}: router missing")
        continue
    exported_config = node["configuration"][0]["content"]
    clean_path = ROOT / "configs" / f"{name.lower()}.cfg"
    if not clean_path.is_file():
        errors.append(f"{name}: missing Git config {clean_path}")
        continue
    clean_config = clean_path.read_text()
    for origin, config in [("CML backup", exported_config), ("Git config", clean_config)]:
        missing = [line for line in common + expected if line not in config]
        if missing:
            errors.extend(f"{name}: {origin}: missing {line}" for line in missing)
        else:
            print(f"PASS {name}: {origin}")

by_id = {node["id"]: node["label"] for node in nodes.values()}
actual_links = {
    frozenset((by_id[link["n1"]], by_id[link["n2"]]))
    for link in lab["links"]
}
expected_links = {frozenset(("PE1", "P1")), frozenset(("P1", "PE2"))}
if expected_links.issubset(actual_links):
    print("PASS topology: PE1--P1--PE2")
else:
    errors.append(f"Topology mismatch: {actual_links}")

terraform_path = ROOT / "terraform" / "lab.tf"
if not terraform_path.is_file():
    errors.append(f"Missing Terraform file: {terraform_path}")
else:
    terraform = terraform_path.read_text()
    for name in required_by_router:
        ref = f"../configs/{name.lower()}.cfg"
        if ref not in terraform:
            errors.append(f"Terraform missing reference: {ref}")
    if not any(e.startswith("Terraform") for e in errors):
        print("PASS Terraform: 3 startup-config references")

if errors:
    sys.exit("FAIL:\n" + "\n".join(errors))

print("PASS offline lab audit (not a live protocol or forwarding test)")
