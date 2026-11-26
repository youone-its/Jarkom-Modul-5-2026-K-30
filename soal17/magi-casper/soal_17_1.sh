cat > soal_17_1.sh << 'EOF'
#!/bin/bash
echo pesan | nc -w2 192.226.4.82 9000
EOF
chmod +x soal_17_1.sh
./soal_17_1.sh