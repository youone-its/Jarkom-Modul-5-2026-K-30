cat > soal_18_1.sh << 'EOF'
#!/bin/bash
echo "===TES PING KE ZERUEL==="
ping -c2 192.226.4.82
EOF
chmod +x soal_18_1.sh
./soal_18_1.sh