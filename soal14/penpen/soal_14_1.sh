cat > soal_14_1.sh << 'EOF'
#!/bin/bash
# /root/pen-pen-fw.sh  Soal 15. Variabel dalam WIB; skrip mengonversi ke UTC (WIB-7).
PILOT_START="08:00"; PILOT_STOP="16:00"; PILOT_DAYS="Mon,Tue,Wed,Thu,Fri"
STAF_START="17:00"; STAF_STOP="23:00"
PILOT_IPS="192.226.4.66 192.226.4.67 192.226.4.68 192.226.3.130"
STAF_IPS="192.226.4.74 192.226.4.75"
DUMMY_IPS="192.226.4.51 192.226.4.50 192.226.4.102"

wib2utc(){ local h=$((10#${1%%:*})) m=$((10#${1##*:})); h=$((h-7)); [ $h -lt 0 ] && h=$((h+24)); printf "%02d:%02d" $h $m; }
prevday(){ local o=""; for d in ${1//,/ }; do case $d in Mon)p=Sun;;Tue)p=Mon;;Wed)p=Tue;;Thu)p=Wed;;Fri)p=Thu;;Sat)p=Fri;;Sun)p=Sat;;esac; o="$o,$p"; done; echo ${o#,}; }
DAYS_UTC=$PILOT_DAYS; [ $((10#${PILOT_START%%:*})) -lt 7 ] && DAYS_UTC=$(prevday $PILOT_DAYS)
TP="-m time --utc --timestart $(wib2utc $PILOT_START) --timestop $(wib2utc $PILOT_STOP) --weekdays $DAYS_UTC"
TS="-m time --utc --timestart $(wib2utc $STAF_START) --timestop $(wib2utc $STAF_STOP)"
echo "UTC: $(date -u)   WIB: $(TZ=Asia/Jakarta date)"

iptables -F INPUT
iptables -A INPUT -i lo -j ACCEPT
grp(){ # ips timeargs  (jadwal dicek SEBELUM rule ESTABLISHED agar ping berulang tidak lolos)
 for ip in $1; do
  iptables -A INPUT -s $ip -p icmp --icmp-type echo-request $2 -j ACCEPT
  iptables -A INPUT -s $ip -p icmp --icmp-type echo-request -j DROP
  iptables -A INPUT -s $ip -p tcp --dport 80 $2 -j ACCEPT
  iptables -A INPUT -s $ip -p tcp --dport 80 -j REJECT --reject-with tcp-reset
 done; }
for ip in $DUMMY_IPS; do                         # Terduga Dummy System: tidak pernah
  iptables -A INPUT -s $ip -p icmp --icmp-type echo-request -j DROP
  iptables -A INPUT -s $ip -p tcp --dport 80 -j REJECT --reject-with tcp-reset
done
grp "$PILOT_IPS" "$TP"
grp "$STAF_IPS" "$TS"
iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
# Lainnya: bebas (policy ACCEPT)
EOF
chmod +x soal_14_1.sh
./soal_14_1.sh