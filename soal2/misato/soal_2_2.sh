cat > soal_2_2.sh << 'EOF'
#!/bin/bash
# Soal 2 - Misato: ping ujung lain tiap link router<->router
echo "== ping Gendo (192.226.4.149)"; ping -c 2 -W 1 192.226.4.149
EOF
