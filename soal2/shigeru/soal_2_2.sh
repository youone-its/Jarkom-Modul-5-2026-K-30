cat > soal_2_2.sh << 'EOF'
#!/bin/bash
# Soal 2 - Shigeru: ping ujung lain tiap link router<->router
echo "== ping Gendo (192.226.4.157)"; ping -c 2 -W 1 192.226.4.157
echo "== ping Makoto (192.226.4.162)"; ping -c 2 -W 1 192.226.4.162
EOF
