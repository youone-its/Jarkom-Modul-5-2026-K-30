cat > soal_7_1.sh << 'EOF'
#!/bin/bash
# Soal 7 - magi-balthasar: install iptables + netcat-traditional, nyalakan listener
# Jalankan: bash soal_7_1.sh
apt-get update && apt-get install -y iptables netcat-traditional procps

listen() { # listen <port> : listener nc permanen, pesan masuk ke /root/nc_<port>.log
  local port=$1
  pkill -f "nc.traditional -l -p $port" 2>/dev/null
  nohup bash -c "while true; do echo \"--- \$(date '+%F %T')\" >> /root/nc_$port.log; nc.traditional -l -p $port >> /root/nc_$port.log; done" >/dev/null 2>&1 &
  echo "[+] listen TCP $port (log: /root/nc_$port.log)"
}
listen 5000
listen 5001

sleep 1; ss -ltnp 2>/dev/null || netstat -ltnp
# Lihat pesan masuk: tail -f /root/nc_5000.log ; tail -f /root/nc_5001.log
EOF
chmod +x soal_7_1.sh
./soal_7_1.sh
