cat > soal_11_1.sh << 'EOF'
#!/bin/bash
# Soal 11 saja (sebelum hardening Soal 12): policy tetap ACCEPT
iptables -C INPUT -p icmp --icmp-type echo-request -j DROP 2>/dev/null || iptables -I INPUT 1 -p icmp --icmp-type echo-request -j DROP

echo "===PING KE BALTHASAR==="
ping -c2 192.226.4.59

echo "===PING KE LILITH==="
ping -c2 192.226.4.74
EOF
chmod +x soal_11_1.sh
./soal_11_1.sh