cat > soal_10_1.sh << 'EOF'
#!/bin/bash
# Soal 10 - jalankan di Unit-01 (juga Unit-02/Unit-00 dan Spy sebagai pembanding)
ping -c 3 8.8.8.8
ping -c 2 192.226.4.74
# Bukti penerjemahan di Gendo: iptables -t nat -L POSTROUTING -n -v ; conntrack -L -p icmp
EOF
chmod +x soal_10_1.sh
./soal_10_1.sh
