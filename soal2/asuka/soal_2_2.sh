cat > soal_2_2.sh << 'EOF'
#!/bin/bash
# Soal 2 - Asuka: ping ujung lain tiap link router<->router
echo "== ping Gendo (192.226.4.165)"; ping -c 2 -W 1 192.226.4.165
echo "== ping Kensuke (192.226.4.122)"; ping -c 2 -W 1 192.226.4.122
echo "== ping Ritsuko (192.226.4.142)"; ping -c 2 -W 1 192.226.4.142
EOF
