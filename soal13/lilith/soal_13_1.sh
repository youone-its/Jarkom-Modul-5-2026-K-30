cat > soal_13_1.sh << 'EOF'
#!/bin/bash
echo "===CONNECT BALTHASAR 5000==="
time nc -zv -w5 192.226.4.59 5000

echo "===CONNECT BALTHASAR 5001==="
time nc -zv -w5 192.226.4.59 5001
EOF
chmod +x soal_13_1.sh
./soal_13_1.sh