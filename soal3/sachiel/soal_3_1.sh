cat > soal_3_1.sh << 'EOF'
#!/bin/bash
# Soal 3 - sachiel: IP + gateway SEMENTARA (tidak persisten, IP permanen di soal 6)
ip link set eth0 up
ip addr flush dev eth0 scope global
ip addr add 192.226.3.130/26 dev eth0
ip route replace default via 192.226.3.129
ip -br a; ip route
EOF
chmod +x soal_3_1.sh
./soal_3_1.sh
