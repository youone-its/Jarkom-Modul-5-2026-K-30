cat > soal_20_1.sh << 'EOF'
#!/bin/bash
# pakai: ./soal_20_1.sh <nama>   (fuyutsuki | shigeru | gendo)
N=$1
[ -n "$N" ] || { echo "pakai: $0 <nama>"; exit 1; }
[ -x /root/$N.sh ] || { echo "/root/$N.sh belum ada"; exit 1; }
P="192.226."
cnt(){ echo "filter=$(iptables -S|wc -l) nat=$(iptables -t nat -S|wc -l) rute=$(ip route|wc -l)"; }
restore(){ iptables-restore < /root/$N.rules; /root/$N.sh; }
echo "== sebelum"; cnt
iptables-save > /root/$N.rules
for t in filter nat mangle raw; do iptables -t $t -F; iptables -t $t -X; done
iptables -P INPUT ACCEPT; iptables -P FORWARD ACCEPT; iptables -P OUTPUT ACCEPT
ip route show | awk -v p="via $P" 'index($0,p){print $1}' | xargs -r -n1 ip route del
echo "== setelah dihapus"; cnt
restore; echo "== pemulihan 1"; cnt
restore; echo "== pemulihan 2 (harus sama)"; cnt
EOF
chmod +x soal_20_1.sh
./soal_20_1.sh fuyutsuki