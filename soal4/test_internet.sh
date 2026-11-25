#!/bin/bash
# Soal 4 - jalankan di Armisael dan Lilith (setelah soal3/<node>.sh dan soal4/dns.sh)
ping -c 3 8.8.8.8
ping -c 3 deb.debian.org
# lalu di Gendo: iptables -t nat -L POSTROUTING -n -v   (lihat counter pkts/bytes)
