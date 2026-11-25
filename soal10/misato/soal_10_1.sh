cat > soal_10_1.sh << 'EOF'
#!/bin/bash
# Soal 10 - Misato: diagnosa + perbaiki setelah break_nat.sh
# Misato TIDAK boleh melakukan NAT; penerjemahan alamat hanya di Gendo.

diag() {
  echo "### iptables-save"; iptables-save 2>/dev/null
  echo "### ip route";      ip route
  echo "### ip rule";       ip rule
  echo "### ip_forward=$(cat /proc/sys/net/ipv4/ip_forward)"
  command -v conntrack >/dev/null && { echo "### conntrack"; conntrack -L 2>/dev/null; }
}

diag > /root/soal10_before.txt 2>&1
echo "[*] kondisi rusak: /root/soal10_before.txt"; grep -E '^-A|^:' /root/soal10_before.txt

setip() { # setip <dev> <ip/prefix>  (idempotent)
  ip link set "$1" up
  ip addr flush dev "$1" scope global
  ip addr add "$2" dev "$1"
}
setip eth0 192.226.4.150/30    # uplink ke Gendo
setip eth1 192.226.4.65/29     # Switch-Cage

# IP forwarding
sysctl -w net.ipv4.ip_forward=1 >/dev/null 2>&1 || echo 1 > /proc/sys/net/ipv4/ip_forward

ip rule | awk -F: '$1!=0 && $1!=32766 && $1!=32767 {print $1}' | while read p; do ip rule del pref "$p"; done
ip route show proto static | while read r; do ip route del $r; done
ip route show proto boot   | while read r; do ip route del $r; done

# Routing statis
ip route replace default via 192.226.4.149   # ke Gendo

if command -v iptables >/dev/null; then
  for t in filter nat mangle raw; do iptables -t $t -F; iptables -t $t -X; done
  iptables -P INPUT ACCEPT; iptables -P FORWARD ACCEPT; iptables -P OUTPUT ACCEPT
fi
command -v conntrack >/dev/null && conntrack -F
diag > /root/soal10_after.txt 2>&1
diff /root/soal10_before.txt /root/soal10_after.txt
EOF
chmod +x soal_10_1.sh
./soal_10_1.sh
