cat > soal_12_2.sh << 'EOF'
#!/bin/bash
# Soal 12. Bukti dulu: iptables -S ; ip route ; cat /etc/resolv.conf ; sysctl net.ipv4.conf.all.rp_filter
echo "nameserver 8.8.8.8" > /etc/resolv.conf
ip route | grep -q '^default' || ip route replace default via 192.226.4.57
/root/soal_12_1.sh
EOF
chmod +x soal_12_2.sh
./soal_12_2.sh