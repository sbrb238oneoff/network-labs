
#!/usr/bin/env python3
import argparse
import getpass
import re
import os

import pexpect

parser = argparse.ArgumentParser(description="Read-only CML router console")
parser.add_argument("--router", choices=["PE1", "P1", "PE2"], required=True)
parser.add_argument("--command", default="show version")
args = parser.parse_args()

command = args.command.strip()
if not command.lower().startswith("show "):
    parser.error("Only 'show' commands are allowed")

password = os.environ.get("CML_PASSWORD") or getpass.getpass(
    "CML developer password: "
)
prompt = rf"(?m)^{re.escape(args.router)}[>#]\s*$"

child = pexpect.spawn(
    "ssh",
    [
        "-tt",
        "-o", "StrictHostKeyChecking=yes",
        "-o", "ConnectTimeout=10",
        "developer@10.10.20.161",
        f"open /SR-MPLS Lab/{args.router}/0",
    ],
    encoding="utf-8",
    timeout=30,
)

try:
    child.expect(r"(?i)password:")
    child.sendline(password)

    child.expect("Connected to CML terminalserver.")

    child.send("\r")
    child.expect(prompt)

    child.sendline("terminal length 0")
    child.expect(prompt)

    child.sendline(command)
    child.expect(prompt, timeout=60)

    print(child.before.strip())

except (pexpect.TIMEOUT, pexpect.EOF) as exc:
    raise SystemExit(
        f"{args.router}: console session failed ({type(exc).__name__})"
    )

finally:
    if child.isalive():
        child.send("\x1d")  # Ctrl+] — disconnect console
        child.close(force=True)
