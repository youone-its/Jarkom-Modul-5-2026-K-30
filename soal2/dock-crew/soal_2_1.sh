cat > soal_2_1.sh << 'EOF'
#!/bin/bash
# Soal 2 - dock-crew (Switch-Dock): IP + gateway
# Jalankan: bash soal_2_1.sh

# ---- Bersihkan config lama ----
ip addr flush dev eth0 scope global
ip route flush dev eth0 2>/dev/null
printf '# dikosongkan oleh soal 2\n' > /etc/network/interfaces

ip link set eth0 up
ip addr flush dev eth0 scope global
ip addr add 192.226.4.34/28 dev eth0
ip route replace default via 192.226.4.33

ip -br a
ip route
ping -c 2 -W 1 192.226.4.33
EOF
chmod +x soal_2_1.sh
./soal_2_1.sh
