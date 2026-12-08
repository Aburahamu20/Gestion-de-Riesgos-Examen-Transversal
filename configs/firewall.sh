#!/bin/bash
# Firewall perimetral con iptables + NAT
# Examen Transversal Final - CSY6122 Gestion de Riesgos en Redes Corporativas (Item 3)
# Interfaces: enp0s3 = Red NAT (salida a Internet) | enp0s8 = Red Interna (172.16.0.0/24) | enp0s9 = Solo Anfitrion (192.168.56.0/24)

# Limpiar reglas previas
iptables -F
iptables -t nat -F

# Politicas por defecto restrictivas (NO se toca OUTPUT)
iptables -P INPUT DROP
iptables -P FORWARD DROP
iptables -P OUTPUT ACCEPT

# Loopback y trafico de retorno al propio firewall
iptables -A INPUT -i lo -j ACCEPT
iptables -A INPUT -m state --state ESTABLISHED,RELATED -j ACCEPT

# NAT: la red interna sale a Internet
iptables -t nat -A POSTROUTING -s 172.16.0.0/24 -o enp0s3 -j MASQUERADE

# FORWARD: salida de la red interna y retorno de lo solicitado (established)
iptables -A FORWARD -s 172.16.0.0/24 -i enp0s8 -o enp0s3 -j ACCEPT
iptables -A FORWARD -i enp0s3 -o enp0s8 -m state --state ESTABLISHED,RELATED -j ACCEPT

# Respuestas de DNS (resolucion de nombres)
iptables -A INPUT -p udp --sport 53 -m state --state ESTABLISHED -j ACCEPT

# SSH al firewall SOLO desde el equipo fisico (red Solo Anfitrion)
iptables -A INPUT -i enp0s9 -s 192.168.56.0/24 -p tcp --dport 22 -j ACCEPT

# Web del firewall SOLO desde la red interna
iptables -A INPUT -i enp0s8 -s 172.16.0.0/24 -p tcp --dport 80 -j ACCEPT

# ICMP (ping) hacia el firewall desde interna y host-only
iptables -A INPUT -p icmp --icmp-type echo-request -s 172.16.0.0/24 -j ACCEPT
iptables -A INPUT -p icmp --icmp-type echo-request -s 192.168.56.0/24 -j ACCEPT

# OSSEC (Item 4): comunicacion agente -> Manager
iptables -A INPUT -i enp0s8 -s 172.16.0.0/24 -p udp --dport 1514 -j ACCEPT
