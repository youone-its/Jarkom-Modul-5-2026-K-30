cat > soal_2_1.sh << 'EOF'
#!/bin/bash
# Soal 2 - Yui: IP address tiap interface + IP forwarding
# Jalankan: bash soal_2_1.sh
KEEP=

# ---- Bersihkan config lama (IP, rute, iptables, file interfaces) ----
for d in $(ls /sys/class/net | grep '^eth'); do
  [ "$d" = "$KEEP" ] && continue
  ip addr flush dev "$d" scope global
done
ip route show | grep -v ' proto kernel ' | grep -v ' proto dhcp ' | grep -v "dev ${KEEP:-none} " | while read r; do ip route del $r; done
if command -v iptables >/dev/null; then
  for t in filter nat mangle raw; do iptables -t $t -F 2>/dev/null; iptables -t $t -X 2>/dev/null; done
  iptables -P INPUT ACCEPT; iptables -P FORWARD ACCEPT; iptables -P OUTPUT ACCEPT
fi
printf '# dikosongkan oleh soal 2\n' > /etc/network/interfaces

setip() { # setip <dev> <ip/prefix>  (idempotent)
  ip link set "$1" up
  ip addr flush dev "$1" scope global
  ip addr add "$2" dev "$1"
}

setip eth0 192.226.4.118/30    # uplink ke Gendo
setip eth1 192.226.3.1/25      # Switch-Hangar
setip eth2 192.226.4.137/30    # link ke Mari
setip eth3 192.226.4.109/30    # link ke Rei
setip eth4 192.226.4.133/30    # link ke Shinji

# IP forwarding
sysctl -w net.ipv4.ip_forward=1 >/dev/null 2>&1 || echo 1 > /proc/sys/net/ipv4/ip_forward

ip -br a
EOF
chmod +x soal_2_1.sh
./soal_2_1.sh
