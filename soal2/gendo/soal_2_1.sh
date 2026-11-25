cat > soal_2_1.sh << 'EOF'
#!/bin/bash
# Soal 2 - Gendo (Gendou): IP address tiap interface + IP forwarding
# Jalankan: bash soal_2_1.sh
KEEP=eth0   # eth0 Gendo = DHCP dari NAT1, jangan dihapus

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
printf 'auto eth0\niface eth0 inet dhcp\n' > /etc/network/interfaces

setip() { # setip <dev> <ip/prefix>  (idempotent)
  ip link set "$1" up
  ip addr flush dev "$1" scope global
  ip addr add "$2" dev "$1"
}

# eth0 -> NAT1 (DHCP). Jangan di-flush, IP dari NAT1 bisa berganti.
ip link set eth0 up
dhcp_eth0() {
  if command -v dhclient >/dev/null; then dhclient -v eth0; return; fi
  if command -v udhcpc  >/dev/null; then udhcpc -i eth0 -n -q; return; fi
  # busybox bawaan GNS3 (selalu ada di container docker GNS3)
  local BB=/gns3/bin/busybox SCRIPT=/tmp/udhcpc.script
  [ -x "$BB" ] || { echo "[!] tidak ada DHCP client"; return 1; }
  # script udhcpc minimal: pasang IP, default route, dan DNS dari NAT1
  cat > $SCRIPT <<'EOS'
#!/bin/sh
case "$1" in
  deconfig) ip addr flush dev "$interface" scope global ;;
  bound|renew)
    ip addr flush dev "$interface" scope global
    ip addr add "$ip/${mask:-24}" dev "$interface"
    for r in $router; do ip route replace default via "$r" dev "$interface"; break; done
    [ -n "$dns" ] && { : > /etc/resolv.conf; for d in $dns; do echo "nameserver $d" >> /etc/resolv.conf; done; }
    ;;
esac
EOS
  chmod +x $SCRIPT
  # tanpa -q: udhcpc tetap jalan di background untuk renew lease (IP NAT1 bisa berganti)
  pkill -f "udhcpc -i eth0" 2>/dev/null
  $BB udhcpc -i eth0 -s $SCRIPT -b -t 5
}
ip -4 addr show dev eth0 | grep -q inet || dhcp_eth0
sleep 2
ip -4 -br addr show dev eth0

setip eth1 192.226.4.117/30    # link ke Yui
setip eth2 192.226.4.113/30    # link ke Hikari
setip eth3 192.226.4.165/30    # link ke Asuka
setip eth4 192.226.4.169/30    # link ke Kaji
setip eth5 192.226.4.149/30    # link ke Misato
setip eth6 192.226.4.157/30    # link ke Shigeru
setip eth7 192.226.4.145/30    # link ke Fuyutsuki
setip eth8 192.226.4.105/30    # Switch-Cmd

# IP forwarding
sysctl -w net.ipv4.ip_forward=1 >/dev/null 2>&1 || echo 1 > /proc/sys/net/ipv4/ip_forward

ip -br a
EOF
