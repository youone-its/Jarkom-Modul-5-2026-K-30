cat > soal_4_2.sh << 'EOF'
#!/bin/bash
# Soal 4 - jalankan di Armisael dan Lilith (setelah soal_4_1.sh = DNS)
ping -c 3 8.8.8.8
ping -c 3 deb.debian.org
# lalu di Gendo: soal_4_2.sh (counter rule NAT)
EOF
chmod +x soal_4_2.sh
./soal_4_2.sh
