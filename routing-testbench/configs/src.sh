#!/bin/sh
# CML Desktop startup configuration; sourced as root by CML.
hostname SRC
ifconfig eth0 172.16.10.10 netmask 255.255.255.0 up
route del default 2>/dev/null || true
route add default gw 172.16.10.1 eth0
