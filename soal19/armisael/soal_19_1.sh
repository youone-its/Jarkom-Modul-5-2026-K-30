cat > soal_19_1.sh << 'EOF'
#!/bin/bash
ping -c2 8.8.8.8
nc -v -w3 8.8.8.8 53
ping -c2 192.226.4.82
nc -v -w3 192.226.4.82 9000
ping -c2 192.226.4.74
nc -v -w3 192.226.4.74 9000
EOF
chmod +x soal_19_1.sh
./soal_19_1.sh