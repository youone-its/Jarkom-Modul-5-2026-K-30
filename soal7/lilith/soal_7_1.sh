cat > soal_7_1.sh << 'EOF'
#!/bin/bash
# Soal 7 - jalankan di Lilith: kirim pesan ke ketiga MAGI + port 5001 Balthasar
command -v nc.traditional >/dev/null || (apt-get update && apt-get install -y netcat-traditional)
send() { echo "$3" | nc.traditional -q 1 -w 3 "$1" "$2"; echo "[$1:$2] exit=$?"; }
send 192.226.4.58 5000 "Halo Casper, dari Lilith"
send 192.226.4.59 5000 "Halo Balthasar:5000, dari Lilith"
send 192.226.4.59 5001 "Halo Balthasar:5001, dari Lilith"
send 192.226.4.60 5000 "Halo Melchior, dari Lilith"
# Di tiap MAGI: cat /root/nc_5000.log (Balthasar juga /root/nc_5001.log)
EOF
chmod +x soal_7_1.sh
./soal_7_1.sh
