#!/bin/bash
# listen.sh PORT "TEKS"  -> listener TCP persisten. Dengan TEKS: membalas TEKS. Tanpa TEKS: mencatat pesan ke /var/log/nc-PORT.log
P=$1; TXT=$2
NC=$(command -v nc.traditional || command -v nc)
cat > /tmp/nc-loop-$P.sh <<EOF
#!/bin/bash
while true; do
 if [ -n "$TXT" ]; then
   if [ "$(basename $NC)" = nc.traditional ]; then echo "$TXT" | $NC -l -p $P -q 1; else echo "$TXT" | $NC -l -p $P; fi
 else $NC -l -p $P >> /var/log/nc-$P.log 2>&1; fi
done
EOF
pkill -f /tmp/nc-loop-$P.sh 2>/dev/null
nohup setsid bash /tmp/nc-loop-$P.sh >/dev/null 2>&1 &
echo "listener $P aktif"
