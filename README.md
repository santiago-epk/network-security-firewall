# Network Security & Firewall Hardening

## Overview
Practical implementations of network perimeter defense, traffic segmentation, and secure routing using MikroTik RouterOS. 

## Infrastructure Configuration
* **Zone Segmentation:** Strict logical separation between WAN, LAN, and DMZ interfaces.
* **Firewall Rule Deployment:** Configuration of stateful firewall rules to explicitly drop invalid connections, block private IP spoofing on the WAN interface, and enforce default-deny policies.
* **Secure Remote Access:** Implementation of restricted SSH and Winbox administrative access, isolated exclusively to authorized IP address lists.
* **ICMP Filtering:** Custom ICMP chains established to permit essential network diagnostics (Echo Reply, Unreachable, Time Exceeded) while dropping potentially malicious packet types.
