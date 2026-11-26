cat > soal_15_1.sh << 'EOF'
#!/bin/bash
echo "===TES PING KE TOKYO3-CORE==="
ping -i 0.1 -c50 192.226.4.106

echo "===TES NORMAL PING==="
for i in $(seq 10); do ping -c1 192.226.4.106; sleep 3; done
EOF
chmod +x soal_15_1.sh
./soal_15_1.sh