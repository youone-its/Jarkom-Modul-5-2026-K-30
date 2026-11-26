cat > soal_17_2.sh << 'EOF'
#!/bin/bash
cat /var/log/nc-9000.log
EOF
chmod +x soal_17_2.sh
./soal_17_2.sh