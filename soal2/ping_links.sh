#!/bin/bash
# Soal 2 - uji ping dua ujung tiap link router<->router.
# Jalankan di router ATAS (parent) tiap link; tiap baris berisi router tempat menjalankan.

# format: <jalankan di>  ping <ip ujung bawah>     |  <jalankan di bawah> ping <ip ujung atas>
# yui        ping -c 2 192.226.4.110   |  rei        ping -c 2 192.226.4.109
# gendo      ping -c 2 192.226.4.114   |  hikari     ping -c 2 192.226.4.113
# gendo      ping -c 2 192.226.4.118   |  yui        ping -c 2 192.226.4.117
# asuka      ping -c 2 192.226.4.122   |  kensuke    ping -c 2 192.226.4.121
# fuyutsuki  ping -c 2 192.226.4.126   |  maya       ping -c 2 192.226.4.125
# hikari     ping -c 2 192.226.4.130   |  kaworu     ping -c 2 192.226.4.129
# yui        ping -c 2 192.226.4.134   |  shinji     ping -c 2 192.226.4.133
# yui        ping -c 2 192.226.4.138   |  mari       ping -c 2 192.226.4.137
# asuka      ping -c 2 192.226.4.142   |  ritsuko    ping -c 2 192.226.4.141
# gendo      ping -c 2 192.226.4.146   |  fuyutsuki  ping -c 2 192.226.4.145
# gendo      ping -c 2 192.226.4.150   |  misato     ping -c 2 192.226.4.149
# fuyutsuki  ping -c 2 192.226.4.154   |  toji       ping -c 2 192.226.4.153
# gendo      ping -c 2 192.226.4.158   |  shigeru    ping -c 2 192.226.4.157
# shigeru    ping -c 2 192.226.4.162   |  makoto     ping -c 2 192.226.4.161
# gendo      ping -c 2 192.226.4.166   |  asuka      ping -c 2 192.226.4.165
# gendo      ping -c 2 192.226.4.170   |  kaji       ping -c 2 192.226.4.169

# Helper: jalankan "bash ping_links.sh <nama-router>" di router tsb untuk ping semua tetangganya
ME="${1:?pakai: bash ping_links.sh <nama-router>}"
case "$ME" in
  gendo) T="192.226.4.118 192.226.4.114 192.226.4.166 192.226.4.170 192.226.4.150 192.226.4.158 192.226.4.146" ;;
  yui) T="192.226.4.117 192.226.4.110 192.226.4.134 192.226.4.138" ;;
  rei) T="192.226.4.109" ;;
  shinji) T="192.226.4.133" ;;
  mari) T="192.226.4.137" ;;
  hikari) T="192.226.4.113 192.226.4.130" ;;
  kaworu) T="192.226.4.129" ;;
  asuka) T="192.226.4.165 192.226.4.122 192.226.4.142" ;;
  kensuke) T="192.226.4.121" ;;
  ritsuko) T="192.226.4.141" ;;
  kaji) T="192.226.4.169" ;;
  misato) T="192.226.4.149" ;;
  shigeru) T="192.226.4.157 192.226.4.162" ;;
  makoto) T="192.226.4.161" ;;
  fuyutsuki) T="192.226.4.145 192.226.4.126 192.226.4.154" ;;
  maya) T="192.226.4.125" ;;
  toji) T="192.226.4.153" ;;
  *) echo "router tidak dikenal"; exit 1 ;;
esac
for t in $T; do echo "== ping $t"; ping -c 2 -W 1 "$t"; done
