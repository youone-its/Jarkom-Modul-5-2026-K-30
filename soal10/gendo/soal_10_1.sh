cat > soal_10_1.sh << 'EOF'
#!/bin/bash
# Soal 10 - Gendo: diagnosa + bersihkan aturan sabotase + pasang ulang konfigurasi final (= soal5 gendo soal_5_1.sh)

diag() {
  echo "### iptables-save"; iptables-save 2>/dev/null
  echo "### ip route";      ip route
  echo "### ip rule";       ip rule
  echo "### ip_forward=$(cat /proc/sys/net/ipv4/ip_forward)"
  command -v conntrack >/dev/null && { echo "### conntrack"; conntrack -L 2>/dev/null; }
}

diag > /root/soal10_before.txt 2>&1
echo "[*] kondisi rusak: /root/soal10_before.txt"; grep -E '^\*|^-A|^:' /root/soal10_before.txt
# bersihkan semua tabel lalu pasang ulang konfigurasi yang benar
if command -v iptables >/dev/null; then
  for t in filter nat mangle raw; do iptables -t $t -F; iptables -t $t -X; done
  iptables -P INPUT ACCEPT; iptables -P FORWARD ACCEPT; iptables -P OUTPUT ACCEPT
fi
ip rule | awk -F: '$1!=0 && $1!=32766 && $1!=32767 {print $1}' | while read p; do ip rule del pref "$p"; done

setip() { # setip <dev> <ip/prefix>  (idempotent)
  ip link set "$1" up
  ip addr flush dev "$1" scope global
  ip addr add "$2" dev "$1"
}

# Konfigurasi interface (persisten, dibaca GNS3 saat boot)
cat > /etc/network/interfaces <<'EOT'
auto eth0
iface eth0 inet dhcp

# link ke Yui
auto eth1
iface eth1 inet static
    address 192.226.4.117
    netmask 255.255.255.252

# link ke Hikari
auto eth2
iface eth2 inet static
    address 192.226.4.113
    netmask 255.255.255.252

# link ke Asuka
auto eth3
iface eth3 inet static
    address 192.226.4.165
    netmask 255.255.255.252

# link ke Kaji
auto eth4
iface eth4 inet static
    address 192.226.4.169
    netmask 255.255.255.252

# link ke Misato
auto eth5
iface eth5 inet static
    address 192.226.4.149
    netmask 255.255.255.252

# link ke Shigeru
auto eth6
iface eth6 inet static
    address 192.226.4.157
    netmask 255.255.255.252

# link ke Fuyutsuki
auto eth7
iface eth7 inet static
    address 192.226.4.145
    netmask 255.255.255.252

# Switch-Cmd
auto eth8
iface eth8 inet static
    address 192.226.4.105
    netmask 255.255.255.252

EOT

# terapkan sekarang tanpa restart node
setip eth1 192.226.4.117/30    # link ke Yui
setip eth2 192.226.4.113/30    # link ke Hikari
setip eth3 192.226.4.165/30    # link ke Asuka
setip eth4 192.226.4.169/30    # link ke Kaji
setip eth5 192.226.4.149/30    # link ke Misato
setip eth6 192.226.4.157/30    # link ke Shigeru
setip eth7 192.226.4.145/30    # link ke Fuyutsuki
setip eth8 192.226.4.105/30    # Switch-Cmd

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

# IP forwarding
sysctl -w net.ipv4.ip_forward=1 >/dev/null 2>&1 || echo 1 > /proc/sys/net/ipv4/ip_forward

# Routing statis
# default route ke NAT1 sudah dipasang otomatis oleh DHCP
ip route replace 192.226.0.0/23     via 192.226.4.118   # cabang Yui
ip route replace 192.226.3.0/25     via 192.226.4.118   # cabang Yui
ip route replace 192.226.4.0/27     via 192.226.4.118   # cabang Yui
ip route replace 192.226.4.32/28    via 192.226.4.118   # cabang Yui
ip route replace 192.226.4.108/30   via 192.226.4.118   # cabang Yui
ip route replace 192.226.4.132/30   via 192.226.4.118   # cabang Yui
ip route replace 192.226.4.136/30   via 192.226.4.118   # cabang Yui
ip route replace 192.226.2.0/24     via 192.226.4.114   # cabang Hikari
ip route replace 192.226.3.224/27   via 192.226.4.114   # cabang Hikari
ip route replace 192.226.4.128/30   via 192.226.4.114   # cabang Hikari
ip route replace 192.226.3.128/26   via 192.226.4.166   # cabang Asuka
ip route replace 192.226.4.48/29    via 192.226.4.166   # cabang Asuka
ip route replace 192.226.4.96/30    via 192.226.4.166   # cabang Asuka
ip route replace 192.226.4.120/30   via 192.226.4.166   # cabang Asuka
ip route replace 192.226.4.140/30   via 192.226.4.166   # cabang Asuka
ip route replace 192.226.4.100/30   via 192.226.4.170   # cabang Kaji
ip route replace 192.226.4.64/29    via 192.226.4.150   # cabang Misato
ip route replace 192.226.4.80/28    via 192.226.4.158   # cabang Shigeru
ip route replace 192.226.4.160/30   via 192.226.4.158   # cabang Shigeru
ip route replace 192.226.3.192/27   via 192.226.4.146   # cabang Fuyutsuki
ip route replace 192.226.4.56/29    via 192.226.4.146   # cabang Fuyutsuki
ip route replace 192.226.4.72/29    via 192.226.4.146   # cabang Fuyutsuki
ip route replace 192.226.4.124/30   via 192.226.4.146   # cabang Fuyutsuki
ip route replace 192.226.4.152/30   via 192.226.4.146   # cabang Fuyutsuki

# ---- Soal 4: NAT (MASQUERADE -> ikut IP eth0 walau IP NAT1 berganti) ----
INTERNAL=192.226.0.0/16
if ! command -v iptables >/dev/null; then
  apt-get update && apt-get install -y iptables
fi
ipt() { # ipt <table> <chain> <rule...>  -> append hanya jika belum ada (idempotent)
  local t=$1; shift
  iptables -t "$t" -C "$@" 2>/dev/null || iptables -t "$t" -A "$@"
}
# hanya traffic dari prefix internal yang keluar lewat NAT1 (eth0) yang di-NAT;
# traffic antar-LAN tidak keluar eth0 -> alamat asli tetap.
ipt nat POSTROUTING -s $INTERNAL -o eth0 -j MASQUERADE

# ---- Soal 5: firewall Gendo ----
iptables -P INPUT DROP
iptables -P FORWARD DROP
# loopback
ipt filter INPUT -i lo -j ACCEPT
# (a) balasan koneksi yang sudah ada
ipt filter INPUT   -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
ipt filter FORWARD -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
# DHCP dari NAT1
ipt filter INPUT -i eth0 -p udp --sport 67 --dport 68 -j ACCEPT
# (d) jaringan internal -> Gendo sendiri
ipt filter INPUT ! -i eth0 -s $INTERNAL -j ACCEPT
# (b) internal -> internet
ipt filter FORWARD ! -i eth0 -s $INTERNAL -o eth0 -j ACCEPT
# (c) antar-LAN
ipt filter FORWARD ! -i eth0 -s $INTERNAL -d $INTERNAL ! -o eth0 -j ACCEPT

ip -br a
ip route
iptables -t nat -L POSTROUTING -n -v
iptables -S

# buang entri conntrack lama (NAT ICMP/TCP lama bisa "nyangkut" dengan terjemahan yang salah)
command -v conntrack >/dev/null || apt-get install -y conntrack
conntrack -F 2>/dev/null
diag > /root/soal10_after.txt 2>&1
diff /root/soal10_before.txt /root/soal10_after.txt
EOF
chmod +x soal_10_1.sh
./soal_10_1.sh
