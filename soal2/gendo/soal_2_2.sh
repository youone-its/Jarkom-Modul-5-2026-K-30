cat > soal_2_2.sh << 'EOF'
#!/bin/bash
# Soal 2 - Gendo (Gendou): ping ujung lain tiap link router<->router
echo "== ping Yui (192.226.4.118)"; ping -c 2 -W 1 192.226.4.118
echo "== ping Hikari (192.226.4.114)"; ping -c 2 -W 1 192.226.4.114
echo "== ping Asuka (192.226.4.166)"; ping -c 2 -W 1 192.226.4.166
echo "== ping Kaji (192.226.4.170)"; ping -c 2 -W 1 192.226.4.170
echo "== ping Misato (192.226.4.150)"; ping -c 2 -W 1 192.226.4.150
echo "== ping Shigeru (192.226.4.158)"; ping -c 2 -W 1 192.226.4.158
echo "== ping Fuyutsuki (192.226.4.146)"; ping -c 2 -W 1 192.226.4.146
EOF
