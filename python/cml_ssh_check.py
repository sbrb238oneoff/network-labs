from getpass import getpass
from netmiko import ConnectHandler

routers = {
    "R1": "10.10.20.181",
    "R2": "10.10.20.182",
}

password = getpass("Cisco SSH password: ")

for name, ip in routers.items():
    print(f"\n=== Connecting to {name} ({ip}) ===")

    with ConnectHandler(
        device_type="cisco_ios",
        host=ip,
        username="labadmin",
        password=password,
    ) as connection:
        print(connection.send_command("show ip interface brief"))
        print(connection.send_command("show ip route"))