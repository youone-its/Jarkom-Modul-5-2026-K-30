cat > soal_9_1.sh << 'EOF'
#!/bin/bash
# Soal 9 - Shigeru: DIAGNOSA lalu PERBAIKI setelah break_routing.sh
# Output sebelum perbaikan disimpan ke /root/soal9_before.txt

diag() {
  echo "### ip -br a";            ip -br a
  echo "### ip link";             ip -o link | awk '{print $2,$3,$9}'
  echo "### ip route (main)";     ip route
  echo "### ip rule";             ip rule
  echo "### ip route show table all (non-main/local)"; ip route show table all | grep -v -e 'table local' -e '^[^ ]* dev .* proto kernel'
  echo "### ip neigh";            ip neigh
  echo "### sysctl";              sysctl net.ipv4.ip_forward net.ipv4.conf.all.rp_filter net.ipv4.conf.all.forwarding 2>/dev/null
  for f in /proc/sys/net/ipv4/conf/*/{rp_filter,forwarding,arp_ignore,arp_filter,proxy_arp}; do echo "$f=$(cat $f)"; done 2>/dev/null
  if command -v iptables >/dev/null; then echo "### iptables-save"; iptables-save; fi
  if command -v nft >/dev/null; then echo "### nft"; nft list ruleset; fi
  if command -v tc >/dev/null; then echo "### tc"; for d in $(ls /sys/class/net); do tc qdisc show dev $d; done; fi
}
diag > /root/soal9_before.txt 2>&1
echo "[*] kondisi rusak tersimpan di /root/soal9_before.txt"

setip() { # setip <dev> <ip/prefix>  (idempotent)
  ip link set "$1" up
  ip addr flush dev "$1" scope global
  ip addr add "$2" dev "$1"
}

# 1) interface up + IP benar (hapus IP siluman yg mungkin ditambahkan)
setip eth0 192.226.4.158/30    # uplink ke Gendo
setip eth1 192.226.4.81/29     # Switch-Monolith
setip eth2 192.226.4.161/30    # link ke Makoto

# MTU normal + hapus qdisc tc (netem loss/delay) jika ada
for d in $(ls /sys/class/net | grep -v lo); do
  ip link set dev $d mtu 1500
  command -v tc >/dev/null && tc qdisc del dev $d root 2>/dev/null
done
# 2) forwarding & rp_filter (rp_filter strict bisa men-drop balasan yang dianggap "salah arah")
sysctl -w net.ipv4.ip_forward=1 >/dev/null
for f in /proc/sys/net/ipv4/conf/*/rp_filter;  do echo 0 > "$f"; done
for f in /proc/sys/net/ipv4/conf/*/forwarding; do echo 1 > "$f"; done
for f in /proc/sys/net/ipv4/conf/*/arp_ignore /proc/sys/net/ipv4/conf/*/arp_filter /proc/sys/net/ipv4/conf/*/proxy_arp; do echo 0 > "$f"; done 2>/dev/null
# 3) policy routing: buang ip rule selain default (0,32766,32767)
ip rule | awk -F: '$1!=0 && $1!=32766 && $1!=32767 {print $1}' | while read p; do ip rule del pref "$p"; done
# 4) rute: hapus semua rute statis (non-kernel) lalu pasang ulang yang benar
ip route show proto boot | while read r; do ip route del $r; done
ip route show proto static | while read r; do ip route del $r; done
for t in $(ip route show table all | grep -o 'table [0-9a-z]*' | awk '{print $2}' | sort -u | grep -v -e local -e main); do ip route flush table $t; done

# Routing statis
ip route replace default via 192.226.4.157   # ke Gendo
ip route replace 192.226.4.88/29    via 192.226.4.162   # cabang Makoto

# 5) firewall: Shigeru belum punya aturan di tahap ini (soal 18 nanti)
if command -v iptables >/dev/null; then
  for t in filter nat mangle raw; do iptables -t $t -F; iptables -t $t -X; done
  iptables -P INPUT ACCEPT; iptables -P FORWARD ACCEPT; iptables -P OUTPUT ACCEPT
fi
command -v nft >/dev/null && nft flush ruleset 2>/dev/null
ip neigh flush all

diag > /root/soal9_after.txt 2>&1
echo "[*] perbedaan (before vs after):"
diff /root/soal9_before.txt /root/soal9_after.txt
ip route
EOF
chmod +x soal_9_1.sh
./soal_9_1.sh
