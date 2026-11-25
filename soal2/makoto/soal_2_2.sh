cat > soal_2_2.sh << 'EOF'
#!/bin/bash
# Soal 2 - Makoto: ping ujung lain tiap link router<->router
echo "== ping Shigeru (192.226.4.161)"; ping -c 2 -W 1 192.226.4.161
EOF
