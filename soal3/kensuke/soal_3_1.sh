cat > soal_3_1.sh << 'EOF'
#!/bin/bash
# Soal 3 - Kensuke: soal 2 (IP+forwarding) + routing statis (ringkas)
# Jalankan: bash soal_3_1.sh

setip() { # setip <dev> <ip/prefix>  (idempotent)
  ip link set "$1" up
  ip addr flush dev "$1" scope global
  ip addr add "$2" dev "$1"
}

# Konfigurasi interface (persisten, dibaca GNS3 saat boot)
cat > /etc/network/interfaces <<'EOT'
# uplink ke Asuka
auto eth0
iface eth0 inet static
    address 192.226.4.122
    netmask 255.255.255.252

# Switch-Bunker
auto eth1
iface eth1 inet static
    address 192.226.3.129
    netmask 255.255.255.192

EOT

# terapkan sekarang tanpa restart node
setip eth0 192.226.4.122/30    # uplink ke Asuka
setip eth1 192.226.3.129/26    # Switch-Bunker

# IP forwarding
sysctl -w net.ipv4.ip_forward=1 >/dev/null 2>&1 || echo 1 > /proc/sys/net/ipv4/ip_forward

# Routing statis
ip route replace default via 192.226.4.121   # ke Asuka

ip -br a
ip route
EOF
chmod +x soal_3_1.sh
./soal_3_1.sh
