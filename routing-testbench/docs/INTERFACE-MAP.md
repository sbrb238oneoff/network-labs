# Interface and IP map

| Device | Interface | Neighbor | Address |
|---|---|---|---|
| SRC | eth0 | R1 Gi0/0 | 172.16.10.10/24, GW 172.16.10.1 |
| R1 | Gi0/0 | SRC eth0 | 172.16.10.1/24 |
| R1 | Gi0/1 | R2 Gi0/0 | 10.0.12.1/30 |
| R1 | Gi0/2 | R5 Gi0/0 | 10.0.15.1/30 |
| R2 | Gi0/0 | R1 Gi0/1 | 10.0.12.2/30 |
| R2 | Gi0/1 | R3 Gi0/0 | 10.0.23.1/30 |
| R2 | Gi0/2 | R5 Gi0/1 | 10.0.25.2/30 |
| R3 | Gi0/0 | R2 Gi0/1 | 10.0.23.2/30 |
| R3 | Gi0/1 | R4 Gi0/0 | 10.0.34.1/30 |
| R4 | Gi0/0 | R3 Gi0/1 | 10.0.34.2/30 |
| R4 | Gi0/1 | RCV eth0 | 172.16.20.1/24 |
| RCV | eth0 | R4 Gi0/1 | 172.16.20.10/24, GW 172.16.20.1 |
| R5 | Gi0/0 | R1 Gi0/2 | 10.0.15.2/30 |
| R5 | Gi0/1 | R2 Gi0/2 | 10.0.25.1/30 |

Router loopbacks: R1 through R5 use 10.255.0.1/32 through 10.255.0.5/32.

## Reserved / future

- R3 Gi0/2 and R5 Gi0/2: optional R3–R5 link for two redistribution points.
- IPsec IKEv2 VTIs between R1 and R4 (requires platform support verification).
- VRF USERS / SERVERS with controlled route leaking.
- Multicast PIM-SM / IGMP.
