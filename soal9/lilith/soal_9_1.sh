cat > soal_9_1.sh << 'EOF'
#!/bin/bash
# Soal 9 - jalankan di Lilith
ping -c 3 192.226.4.83
# di Armisael (gejala awal): ping -c 3 192.226.4.81  (gateway sendiri)
EOF
chmod +x soal_9_1.sh
./soal_9_1.sh
