# Progressive routing exercises

1. **Layer 3 baseline**: Verify all directly connected links; no dynamic routing yet. SRC ↔ RCV is expected to fail across the network.
2. **OSPF**: R1, R2, R5; Area 0, cost manipulation, ECMP / failover.
3. **EIGRP**: R2 ↔ R3; DUAL, topology, successor/feasible successor. Add a redundant adjacency later for real feasible-successor scenarios.
4. **eBGP**: R3 (AS 65003) ↔ R4 (AS 65004); route advertisements, next-hop, AS-PATH, prefix-lists.
5. **Controlled redistribution**: R2 OSPF↔EIGRP; R3 EIGRP↔BGP; seed metrics, route-maps, tags, filtering, loops.
6. **VRF-Lite**: USERS / SERVERS, route-leaking and ACLs; keep disconnected from earlier exercises until explicit phase.
7. **IPsec**: IKEv2 VTI R1–R4 if IOSv / selected IOS-XE image supports required commands; avoid routing tunnel endpoints into tunnel itself.
8. **Multicast**: PIM-SM RP, IGMP, RPF, Linux multicast UDP tests. Note that per-VRF multicast requires additional design.
9. **Automation**: Git-tracked Ansible checks and deliberate break/fix runbooks.

Important: enabling multiple redistribution points without prefix filters/route tags may create route feedback. Build incremental checkpoints.
