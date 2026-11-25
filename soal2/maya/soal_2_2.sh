cat > soal_2_2.sh << 'EOF'
#!/bin/bash
# Soal 2 - Maya: ping ujung lain tiap link router<->router
echo "== ping Fuyutsuki (192.226.4.125)"; ping -c 2 -W 1 192.226.4.125
EOF
