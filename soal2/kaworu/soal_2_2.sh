cat > soal_2_2.sh << 'EOF'
#!/bin/bash
# Soal 2 - Kaworu: ping ujung lain tiap link router<->router
echo "== ping Hikari (192.226.4.129)"; ping -c 2 -W 1 192.226.4.129
EOF
