cat > soal_17_1.sh << 'EOF'
#!/bin/bash
# Soal 18 (di Fuyutsuki). Balasan otomatis di-un-NAT oleh conntrack sehingga tampak dari Zeruel.
SPEC="-s 192.226.4.58 -d 192.226.4.82 -p tcp -j DNAT --to-destination 192.226.3.195"
iptables -t nat -C PREROUTING $SPEC 2>/dev/null || iptables -t nat -A PREROUTING $SPEC
# tabel conntrack:  apt-get install -y conntrack && conntrack -L -p tcp   (atau: cat /proc/net/nf_conntrack)
EOF
chmod +x soal_17_1.sh
./soal_17_1.sh