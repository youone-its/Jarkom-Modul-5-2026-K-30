#!/bin/bash
# Soal 3 - Kaji: soal 2 (IP+forwarding) + routing statis (ringkas)
# Simpan sebagai /root/kaji.sh lalu jalankan: bash /root/kaji.sh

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
    address 192.226.4.170
    netmask 255.255.255.252

# Switch-Intel
auto eth1
iface eth1 inet static
    address 192.226.4.101
    netmask 255.255.255.252

EOT

# terapkan sekarang tanpa restart node
setip eth0 192.226.4.170/30    # uplink ke Gendo
setip eth1 192.226.4.101/30    # Switch-Intel

# IP forwarding
sysctl -w net.ipv4.ip_forward=1 >/dev/null 2>&1 || echo 1 > /proc/sys/net/ipv4/ip_forward

# Routing statis
ip route replace default via 192.226.4.169   # ke Gendo

ip -br a
ip route
