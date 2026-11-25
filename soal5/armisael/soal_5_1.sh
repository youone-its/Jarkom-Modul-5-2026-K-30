cat > soal_5_1.sh << 'EOF'
#!/bin/bash
# Soal 5
# Di Gendo   : iptables -S
# Di Armisael: ping -c 3 8.8.8.8
ping -c 3 8.8.8.8
EOF
chmod +x soal_5_1.sh
./soal_5_1.sh
