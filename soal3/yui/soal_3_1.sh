cat > soal_3_1.sh << 'EOF'
#!/bin/bash
# Soal 3 - Yui: soal 2 (IP+forwarding) + routing statis (ringkas)
# Jalankan: bash soal_3_1.sh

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
    address 192.226.4.118
    netmask 255.255.255.252

# Switch-Hangar
auto eth1
iface eth1 inet static
    address 192.226.3.1
    netmask 255.255.255.128

# link ke Mari
auto eth2
iface eth2 inet static
    address 192.226.4.137
    netmask 255.255.255.252

# link ke Rei
auto eth3
iface eth3 inet static
    address 192.226.4.109
    netmask 255.255.255.252

# link ke Shinji
auto eth4
iface eth4 inet static
    address 192.226.4.133
    netmask 255.255.255.252

EOT

# terapkan sekarang tanpa restart node
setip eth0 192.226.4.118/30    # uplink ke Gendo
setip eth1 192.226.3.1/25      # Switch-Hangar
setip eth2 192.226.4.137/30    # link ke Mari
setip eth3 192.226.4.109/30    # link ke Rei
setip eth4 192.226.4.133/30    # link ke Shinji

# IP forwarding
sysctl -w net.ipv4.ip_forward=1 >/dev/null 2>&1 || echo 1 > /proc/sys/net/ipv4/ip_forward

# Routing statis
ip route replace default via 192.226.4.117   # ke Gendo
ip route replace 192.226.0.0/23     via 192.226.4.110   # cabang Rei
ip route replace 192.226.4.0/27     via 192.226.4.134   # cabang Shinji
ip route replace 192.226.4.32/28    via 192.226.4.138   # cabang Mari

ip -br a
ip route
EOF
chmod +x soal_3_1.sh
./soal_3_1.sh
