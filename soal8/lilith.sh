#!/bin/bash
# Soal 8 - jalankan di Lilith
PENPEN=192.226.3.195
CORE=192.226.4.106
t() { echo "== $1:$2"; s=$(date +%s.%N); nc.traditional -v -w 3 "$1" "$2" </dev/null; rc=$?; e=$(date +%s.%N); echo "exit=$rc durasi=$(echo "$e - $s" | bc 2>/dev/null || echo ?)s"; }
t $PENPEN 80
t $CORE 80
t $CORE 8080
# port yang tidak dilayani -> RST, langsung "Connection refused" (bukan menggantung sampai -w 3)
t $CORE 22
t $PENPEN 22
