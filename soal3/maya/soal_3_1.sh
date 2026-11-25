cat > soal_3_1.sh << 'EOF'
#!/bin/bash
# Soal 3 - Maya: soal 2 (IP+forwarding) + routing statis (ringkas)
# Jalankan: bash soal_3_1.sh

setip() { # setip <dev> <ip/prefix>  (idempotent)
  ip link set "$1" up
  ip addr flush dev "$1" scope global
  ip addr add "$2" dev "$1"
}

# Konfigurasi interface (persisten, dibaca GNS3 saat boot)
cat > /etc/network/interfaces <<'EOT'
# uplink ke Fuyutsuki
auto eth0
iface eth0 inet static
    address 192.226.4.126
    netmask 255.255.255.252

# Switch-Medic
auto eth1
iface eth1 inet static
    address 192.226.3.193
    netmask 255.255.255.224

EOT

# terapkan sekarang tanpa restart node
setip eth0 192.226.4.126/30    # uplink ke Fuyutsuki
setip eth1 192.226.3.193/27    # Switch-Medic

# IP forwarding
sysctl -w net.ipv4.ip_forward=1 >/dev/null 2>&1 || echo 1 > /proc/sys/net/ipv4/ip_forward

# Routing statis
ip route replace default via 192.226.4.125   # ke Fuyutsuki

ip -br a
ip route
EOF
chmod +x soal_3_1.sh
./soal_3_1.sh
