cat > soal_18_1.sh << 'EOF'
#!/bin/bash
# /root/shigeru-fw.sh  Soal 19. eth0 = sisi Shigeru yang menghadap Gendo (arah datang).
UP=eth0
TERMINAL=192.226.4.56/29
iptables -F FORWARD
iptables -A FORWARD -i $UP -p icmp --icmp-type echo-request -s $TERMINAL -j ACCEPT   # pengecualian: ping dari Terminal
iptables -A FORWARD -i $UP -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT      # balasan koneksi yang dimulai dari zona
iptables -A FORWARD -i $UP -j DROP                                                   # sisanya dari luar: tolak
EOF
chmod +x soal_18_1.sh
./soal_18_1.sh