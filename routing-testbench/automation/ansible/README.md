# Routing Testbench — read-only running-config vs Git audit

## Execution environment
- VS Code remote into OrbStack Ubuntu `netlab`.
- Python venv: YES, `source ~/.venvs/network-labs/bin/activate`.
- CML VPN must be connected, and *direct SSH* from the Ansible controller to each IOSv management address must work.
- The current seven-link topology does **not** include dedicated management connectivity. CML console-server SSH (`ssh developer@<CML> 'open ...'`) is not the same as direct SSH to IOSv; the inventory is a template until that connectivity is established.
- `audit_running_vs_git.yml` will **not** push device configuration or update Terraform/Git.

## Install collections (inside virtualenv)
```sh
ansible-galaxy collection install cisco.ios ansible.netcommon
```

## Configure
Copy `inventory.example.yml` to `inventory.yml`, replace all placeholders with *routable* IOSv SSH management IPs, and set the router SSH username. Keep router credentials out of Git. Use `-k` (`--ask-pass`) at runtime to prompt for the router's SSH password.

Make sure `routing-testbench/backups/` and `routing-testbench/automation/ansible/inventory.yml` are ignored by Git; raw backups may contain password hashes or secrets.

## Test against one router, then all five
From `routing-testbench/automation/ansible`:
```sh
ansible-inventory -i inventory.yml --graph
ansible-playbook -i inventory.yml audit_running_vs_git.yml -k --diff --limit R1
ansible-playbook -i inventory.yml audit_running_vs_git.yml -k --diff
```
- `-i`: select inventory.
- `-k`: prompt for SSH login password (not SSH key passphrase).
- `--diff`: show the IOS running-config versus intended Git configuration differences.
- `--limit R1`: execute only against router R1.

## Review before committing
- Live backups are saved to `routing-testbench/backups/live/r1.cfg` etc.
- Git baselines stay at `routing-testbench/configs/r1.cfg` etc.
- IOSv may expand, reorder, or suppress default commands. Some differences are noise, not actual intent drift. Manually reconcile changes into the Git startup files and test redeployment on a new lab. Do not blindly replace the Terraform startup configs with the full live running-config.
- Do not run `terraform apply` solely to sync running configs; the CML provider may replace nodes.

## Important limitations
- No management SSH path: the playbook will not connect. Add external-management connectivity in a future Terraform revision or use CML's Extract Config workflow as a manual fallback.
- This audit does not scrub secrets from backup files. Keep backups local/ignored unless sanitized.
