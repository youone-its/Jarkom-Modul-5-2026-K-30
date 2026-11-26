cat > soal_19_1.sh << 'EOF'
#!/bin/bash
# Soal 20 (di Shigeru, gateway Armisael): blok masuk/keluar Armisael, termasuk ke gateway sendiri
A=192.226.4.83
add(){ c=$1; shift; iptables -C $c "$@" 2>/dev/null || iptables -I $c 1 "$@"; }
add INPUT   -s $A -j DROP     # Armisael -> Shigeru
add OUTPUT  -d $A -j DROP     # Shigeru -> Armisael
add FORWARD -s $A -j DROP     # Armisael -> luar
add FORWARD -d $A -j DROP     # luar -> Armisael
# opsional (kalau IP bisa dipalsukan): -m mac --mac-source <MAC-Armisael> pada INPUT/FORWARD
EOF
chmod +x soal_19_1.sh
./soal_19_1.sh