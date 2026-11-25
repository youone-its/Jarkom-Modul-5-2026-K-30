#!/bin/bash
# Soal 2 - Asuka: IP address tiap interface + IP forwarding
# Simpan sebagai /root/asuka.sh lalu jalankan: bash /root/asuka.sh

setip() { # setip <dev> <ip/prefix>  (idempotent)
  ip link set "$1" up
  ip addr flush dev "$1" scope global
  ip addr add "$2" dev "$1"
}

# Konfigurasi interface (persisten, dibaca GNS3 saat boot)
cat > /etc/network/interfaces <<'EOT'
# uplink ke Gendo
auto eth0
iface eth0 inet static
    address 192.226.4.166
    netmask 255.255.255.252

# Switch-Archive
auto eth1
iface eth1 inet static
    address 192.226.4.97
    netmask 255.255.255.252

# link ke Kensuke
auto eth2
iface eth2 inet static
    address 192.226.4.121
    netmask 255.255.255.252

# link ke Ritsuko
auto eth3
iface eth3 inet static
    address 192.226.4.141
    netmask 255.255.255.252

EOT

# terapkan sekarang tanpa restart node
setip eth0 192.226.4.166/30    # uplink ke Gendo
setip eth1 192.226.4.97/30     # Switch-Archive
setip eth2 192.226.4.121/30    # link ke Kensuke
setip eth3 192.226.4.141/30    # link ke Ritsuko

# IP forwarding
sysctl -w net.ipv4.ip_forward=1 >/dev/null 2>&1 || echo 1 > /proc/sys/net/ipv4/ip_forward

ip -br a
