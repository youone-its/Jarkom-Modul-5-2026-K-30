cat > soal_16_2.sh << 'EOF'
#!/bin/bash
iptables -L INPUT -v -n | grep SCAN
EOF
chmod +x soal_16_2.sh
./soal_16_2.sh