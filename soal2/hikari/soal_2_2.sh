cat > soal_2_2.sh << 'EOF'
#!/bin/bash
# Soal 2 - Hikari: ping ujung lain tiap link router<->router
echo "== ping Gendo (192.226.4.113)"; ping -c 2 -W 1 192.226.4.113
echo "== ping Kaworu (192.226.4.130)"; ping -c 2 -W 1 192.226.4.130
EOF
