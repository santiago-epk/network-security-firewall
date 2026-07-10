# 2025-12-17 15:58:01 by RouterOS 7.20.4
# system id = YXVcyMt8imG
#
/interface ethernet
set [ find default-name=ether1 ] disable-running-check=no name=ether1-WAN
set [ find default-name=ether2 ] disable-running-check=no name=ether2-LAN
set [ find default-name=ether3 ] disable-running-check=no name=ether3-DMZ
/ip pool
add name=dhcp_pool0 ranges=192.168.10.2-192.168.10.254
add name=dhcp_pool1 ranges=192.168.10.2-192.168.10.254
/ip dhcp-server
add address-pool=dhcp_pool1 interface=ether2-LAN name=dhcp1
/ip address
add address=192.168.10.1/24 interface=ether2-LAN network=192.168.10.0
add address=172.16.20.1/24 interface=ether3-DMZ network=172.16.20.0
/ip dhcp-client
add interface=ether1-WAN
/ip dhcp-server lease
add address=192.168.10.254 client-id=1:8:0:27:b9:c9:2e mac-address=\
    08:00:27:B9:C9:2E server=dhcp1
/ip dhcp-server network
add address=192.168.10.0/24 dns-server=172.16.20.10 gateway=192.168.10.1
/ip dns
set allow-remote-requests=yes servers=8.8.8.8,8.8.4.4
/ip firewall address-list
add address=192.168.0.0/24 comment=\
    "IP\B4S AUTORIZADAS PARA ADMIN EN WINBOX Y SSH" list=RED_ADMIN
add address=10.0.0.0/8 comment="DEF. DE REDES PRIVADAS PARA ANTI SPOOFING" \
    list=IPS_PRIVADAS
add address=172.16.0.0/12 comment="DEF. DE REDES PRIVADAS PARA ANTI SPOOFING" \
    list=IPS_PRIVADAS
/ip firewall filter
add action=accept chain=forward comment=\
    "ACEPTAR CONEXIONES ESTABLECIDAS Y RELACIONADAS (FORWARD)" \
    connection-state=established,related
add action=accept chain=input comment=\
    "ACEPTAR CONEXIONES ESTABLECIDAS (INPUT)" connection-state=\
    established,related
add action=drop chain=forward comment="CONEXIONES INVALIDAS (INPUT)" \
    connection-state=invalid connection-type=""
add action=drop chain=forward comment="CONEXIONES INVALIDAS (FORWARD)" \
    connection-state=invalid
add action=accept chain=input comment="SERVICIOS NTP Y DNS" protocol=udp \
    src-port=53
add action=accept chain=input comment="SERVICIOS NTP Y DNS" protocol=udp \
    src-port=123
add action=accept chain=forward comment="PARA QUE EL DMZ SALGA A BUSCAR DNS" \
    dst-port=53 protocol=udp src-address=172.16.20.10
add action=drop chain=input comment="BLOQUEO ENTRADA IPS PRIVADAS (INPUT)" \
    in-interface=ether1-WAN src-address-list=IPS_PRIVADAS
add action=drop chain=forward comment=\
    "BLOQUEO A ENTRADA IPS PRIVADAS (FORWARD)" in-interface=ether1-WAN \
    src-address-list=IPS_PRIVADAS
add action=drop chain=forward comment="BLOQUEO DE SALIDA A IP PRIVADA" \
    dst-address-list=IPS_PRIVADAS out-interface=ether1-WAN
add action=jump chain=forward comment="JUMP A ICMP-CHAIN (FORWARD)" \
    jump-target=icmp-chain protocol=icmp
add action=jump chain=input comment="JUMP A ICMP-CHAIN (INPUT)" jump-target=\
    icmp-chain protocol=icmp
add action=accept chain=input comment=\
    "PERMITE ACCESO A WINBOX DESDE IPS AUTORIZADOS" dst-port=8291,22 \
    in-interface=ether1-WAN protocol=tcp src-address-list=RED_ADMIN
add action=drop chain=input comment=\
    "BLOQUEO DE ACCESOS A WINBOX DESDE IPS NO AUTORIZADOS" dst-port=8291,22 \
    protocol=tcp
add action=accept chain=forward comment=\
    "PERMITE CONEXION SSH DESDE LA DMZ HASTA LA LAN" dst-address=\
    192.168.10.254 dst-port=22 protocol=tcp src-address=172.16.20.10
add action=accept chain=forward comment=\
    "PERMITE SALIDA HTTP DE LA MAQUINA LAN" dst-port=80 in-interface=\
    ether2-LAN out-interface=ether1-WAN protocol=tcp src-port=""
add action=accept chain=forward comment=\
    "PERMITE LA SALIDA HTTPS DE LA MAQUINA LAN" dst-port=443 in-interface=\
    ether2-LAN out-interface=ether1-WAN protocol=tcp
add action=accept chain=forward comment=\
    "ACCESO DE LA MAQUINA LAN POR SSH AL SERVIDOR DMZ" dst-address=\
    172.16.20.10 dst-address-list="" dst-port=22 in-interface=ether2-LAN \
    protocol=tcp
add action=accept chain=forward comment=\
    "ACCESO DE LA MAQUINA LAN AL HTTPS DE LA DMZ" dst-address=172.16.20.10 \
    dst-port=443 in-interface=ether2-LAN protocol=tcp
add action=accept chain=forward comment=\
    "DESDE LA LAN CONSULTAS DNS AL SERVIDOR DMZ" dst-address=172.16.20.10 \
    dst-port=53 protocol=udp src-address=192.168.10.254
add action=accept chain=forward comment="ACCESO PUBLICO AL SERVIDOR NAT" \
    dst-address=172.16.20.10 dst-port=443 protocol=tcp
add action=accept chain=icmp-chain comment=\
    "PERMITIR SOLO BUENOS COMENTARIOS ICMP (ECHO REPLY)" icmp-options=0:0-255 \
    protocol=icmp
add action=accept chain=icmp-chain comment=\
    "PERMITIR SOLO BUENOS MENSAJES ICMP \"DESTINATION UNREACHABLE\"" \
    icmp-options=3:0-255 protocol=icmp
add action=accept chain=icmp-chain comment=\
    "PERMITIR SOLO BUENOS MENSAJES ICMP \"ECHO REQUEST\"" icmp-options=\
    8:0-255 protocol=icmp
add action=accept chain=icmp-chain comment=\
    "PERMITIR SOLO BUENOS MENSAJES ICMP \" TIEMPO EXCEDIDO\" " icmp-options=\
    11:0-255 protocol=icmp
add action=drop chain=icmp-chain comment=\
    "DROP DE EL RESTO DE MENSAJES \"NO BUENOS\" DE ICMP" protocol=icmp
add action=drop chain=forward comment="TAPON FINAL" connection-state=""
add action=drop chain=input comment="TAPON FINAL (INPUT)"
/ip firewall nat
add action=masquerade chain=srcnat comment=\
    "MASQUERADE PARA SALIDA A INTERNET" out-interface=ether1-WAN
add action=dst-nat chain=dstnat comment="HTTPS HACIA LA DMZ" dst-address=\
    192.168.0.103 dst-port=443 protocol=tcp to-addresses=172.16.20.10 \
    to-ports=443
/ip service
set ftp disabled=yes
set telnet disabled=yes
set www disabled=yes
set api disabled=yes
set api-ssl disabled=yes
/system clock
set time-zone-name=America/Argentina/Cordoba
/system ntp client
set enabled=yes
/system ntp client servers
add address=216.239.35.0
add address=162.159.200.1
