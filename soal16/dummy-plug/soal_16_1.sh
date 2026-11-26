cat > soal_16_1.sh << 'EOF'
#!/bin/bash
echo "===TES CONNECTION TO TOKYO 22==="
nc -w2 -z 192.226.4.106 22

echo "===TES CONNECTION TO TOKYO 23==="
nc -w2 -z 192.226.4.106 23

echo "===TES CONNECTION TO TOKYO 3306==="
nc -w2 -z 192.226.4.106 3306

echo "===TES CONNECTION TO TOKYO 80==="
nc -w2 -z 192.226.4.106 80

echo "===TES CONNECTION TO TOKYO 8080==="
nc -w2 -z 192.226.4.106 8080
EOF
chmod +x soal_16_1.sh
./soal_16_1.sh