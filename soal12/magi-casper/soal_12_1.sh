cat > soal_12_1.sh << 'EOF'
#!/bin/bash
# /root/casper-hardening.sh
iptables -P INPUT ACCEPT; iptables -P OUTPUT ACCEPT
iptables -F; iptables -X
iptables -A INPUT -i lo -j ACCEPT
iptables -A INPUT -p icmp --icmp-type echo-request -j DROP
iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A INPUT -p tcp --dport 5000 -j ACCEPT
iptables -P INPUT DROP; iptables -P FORWARD DROP; iptables -P OUTPUT ACCEPT
EOF
chmod +x soal_12_1.sh