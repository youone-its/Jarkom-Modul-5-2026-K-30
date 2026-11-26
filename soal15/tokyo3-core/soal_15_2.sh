cat > soal_15_2.sh << 'EOF'
#!/bin/bash
iptables -L INPUT -v -n -x
EOF
chmod +x soal_15_2.sh
./soal_15_2.sh