cat > soal_11_1.sh << 'EOF'
#!/bin/bash

echo "===PING KE CASPER==="
ping -c2 192.226.4.58
EOF
chmod +x soal_11_1.sh
./soal_11_1.sh