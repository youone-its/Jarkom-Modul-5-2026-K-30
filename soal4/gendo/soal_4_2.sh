cat > soal_4_2.sh << 'EOF'
#!/bin/bash
# Soal 4 - Gendo: tampilkan counter rule NAT (jalankan setelah uji ping dari Armisael & Lilith)
iptables -t nat -L POSTROUTING -n -v
EOF
chmod +x soal_4_2.sh
./soal_4_2.sh
