cat > soal_3_1.sh << 'EOF'
#!/bin/bash
# Soal 3 - comm-net: IP + gateway SEMENTARA (tidak persisten, IP permanen di soal 6)
ip link set eth0 up
ip addr flush dev eth0 scope global
ip addr add 192.226.2.2/24 dev eth0
ip route replace default via 192.226.2.1
ip -br a; ip route
EOF
chmod +x soal_3_1.sh
./soal_3_1.sh
