cat > soal_8_1.sh << 'EOF'
#!/bin/bash
# Soal 8 - jalankan di Lilith
PENPEN=192.226.3.195
CORE=192.226.4.106
t() { # -n: tanpa reverse DNS, durasi dihitung dalam ms
  echo "== $1:$2"
  local s=$(date +%s%N)
  nc.traditional -n -v -w 3 "$1" "$2" </dev/null
  local rc=$? e=$(date +%s%N)
  echo "exit=$rc durasi=$(( (e - s) / 1000000 ))ms"
}
t $PENPEN 80
t $CORE 80
t $CORE 8080
# port yang tidak dilayani -> RST, langsung "Connection refused" (bukan menggantung sampai -w 3)
t $CORE 22
t $PENPEN 22
EOF
chmod +x soal_8_1.sh
./soal_8_1.sh
