from getpass import getpass
from netmiko import ConnectHandler

r1 = {
    "device_type": "cisco_ios_telnet",
    "host": "10.10.20.171",
    "username": "cisco",
    "password": getpass("R1 password: "),
    "secret": getpass("Enable password: "),
}

print("Connecting to R1...")

with ConnectHandler(**r1) as connection:
    connection.enable()

    print("\n=== SHOW VERSION ===")
    print(connection.send_command("show version"))

    print("\n=== SHOW IP INTERFACE BRIEF ===")
    print(connection.send_command("show ip interface brief"))

    print("\n=== SHOW IP ROUTE ===")
    print(connection.send_command("show ip route"))
