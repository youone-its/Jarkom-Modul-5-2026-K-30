cat > soal_16_1.sh << 'EOF'
#!/bin/bash
# /root/tokyo3-core-fw.sh  Soal 16 + 17
DUMMY=192.226.4.51
sysctl -w net.netfilter.nf_log_all_netns=1 2>/dev/null
iptables -F INPUT
# Soal 17: catat lalu tolak seketika (port sensitif)
iptables -A INPUT -s $DUMMY -p tcp --syn -m multiport --dports 22,23,3306 -j LOG --log-prefix "SCAN-NERV: " --log-level 4
iptables -A INPUT -s $DUMMY -p tcp -m multiport --dports 22,23,3306 -j REJECT --reject-with tcp-reset
# Soal 16: hanya echo-request MASUK (INPUT) yang dibatasi; ping keluar Tokyo3-Core tidak tersentuh
iptables -A INPUT -p icmp --icmp-type echo-request -m limit --limit 5/second --limit-burst 5 -j ACCEPT
iptables -A INPUT -p icmp --icmp-type echo-request -j DROP
EOF
chmod +x soal_16_1.sh
./soal_16_1.sh