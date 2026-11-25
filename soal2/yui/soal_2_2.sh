cat > soal_2_2.sh << 'EOF'
#!/bin/bash
# Soal 2 - Yui: ping ujung lain tiap link router<->router
echo "== ping Gendo (192.226.4.117)"; ping -c 2 -W 1 192.226.4.117
echo "== ping Rei (192.226.4.110)"; ping -c 2 -W 1 192.226.4.110
echo "== ping Shinji (192.226.4.134)"; ping -c 2 -W 1 192.226.4.134
echo "== ping Mari (192.226.4.138)"; ping -c 2 -W 1 192.226.4.138
EOF
