cat > soal_12_1.sh << 'EOF'
#!/bin/bash

echo "===CONNECT PORT 5000 KE CASPER==="
nc -zv 192.226.4.58 5000
EOF
chmod +x soal_12_1.sh
./soal_12_1.sh