cat > soal_4_1.sh << 'EOF'
#!/bin/bash
# Soal 4 - jalankan di SEMUA node (router & host) sebelum apt-get:
# resolver lewat internet (NAT di Gendo). 192.168.122.1 = DNS dari NAT1 (cadangan).
cat > /etc/resolv.conf <<EOT
nameserver 8.8.8.8
nameserver 192.168.122.1
EOT
cat /etc/resolv.conf
EOF
chmod +x soal_4_1.sh
./soal_4_1.sh
