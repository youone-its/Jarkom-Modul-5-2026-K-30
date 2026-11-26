cat > soal_19_1.sh << 'EOF'
#!/bin/bash
# Soal 20 (di Zeruel, BUKAN di Armisael): tetangga satu switch tidak lewat router, jadi diblok di sisinya
A=192.226.4.83
add(){ c=$1; shift; iptables -C $c "$@" 2>/dev/null || iptables -I $c 1 "$@"; }
add INPUT  -s $A -j DROP
add OUTPUT -d $A -j DROP
EOF
chmod +x soal_19_1.sh
./soal_19_1.sh