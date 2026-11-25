cat > soal_6_1.sh << 'EOF'
#!/bin/bash
# Soal 6 - relay-node (Switch-Relay): IP statis + gateway, persisten
# GNS3 menyimpan /etc/network (volume persisten) dan menjalankan ifup saat boot.
cat > /etc/network/interfaces <<EOT
auto eth0
iface eth0 inet static
    address 192.226.3.226
    netmask 255.255.255.224
    gateway 192.226.3.225
    up echo "nameserver 8.8.8.8" > /etc/resolv.conf
    up echo "nameserver 192.168.122.1" >> /etc/resolv.conf
EOT

# terapkan sekarang juga
ip link set eth0 up
ip addr flush dev eth0 scope global
ip addr add 192.226.3.226/27 dev eth0
ip route replace default via 192.226.3.225
printf "nameserver 8.8.8.8\nnameserver 192.168.122.1\n" > /etc/resolv.conf

ip -br a
ping -c 2 -W 1 192.226.3.225
EOF
chmod +x soal_6_1.sh
./soal_6_1.sh
