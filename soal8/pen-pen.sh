#!/bin/bash
# Soal 8 - Pen-Pen: port 80 -> Welcome to {hostname}
# Simpan sebagai /root/pen-pen.sh
apt-get update && apt-get install -y iptables netcat-traditional procps

serve() { # serve <port> <pesan> : jawab setiap koneksi dengan pesan
  local port=$1 msg=$2
  pkill -f "nc.traditional -l -p $port" 2>/dev/null
  nohup bash -c "while true; do echo '$msg' | nc.traditional -l -p $port -q 1; done" >/dev/null 2>&1 &
  echo "[+] TCP $port -> $msg"
}
serve 80 "Welcome to $(hostname)"
