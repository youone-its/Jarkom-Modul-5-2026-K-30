cat > soal_13_1.sh << 'EOF'
#!/bin/bash
# /root/magi-balthasar-fw.sh  Soal 14
ALLOW="192.226.4.58 192.226.4.66 192.226.4.67 192.226.4.68 192.226.3.130"     # Casper + semua Pilot (Unit-01/02/00 dan Sachiel)
iptables -F INPUT
iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
for s in $ALLOW; do iptables -A INPUT -p tcp -m multiport --dports 5000,5001 -s $s -j ACCEPT; done
iptables -A INPUT -p tcp -m multiport --dports 5000,5001 -j REJECT --reject-with tcp-reset   # ditolak seketika

echo "===Test PING 8.8.8.8==="
ping -c2 8.8.8.8
EOF
chmod +x soal_13_1.sh
./soal_13_1.sh