#!/bin/sh
# CML Desktop startup configuration; sourced as root by CML.
hostname RCV
ifconfig eth0 172.16.20.10 netmask 255.255.255.0 up
route del default 2>/dev/null || true
route add default gw 172.16.20.1 eth0
