cat > soal_2_2.sh << 'EOF'
#!/bin/bash
# Soal 2 - Shinji: ping ujung lain tiap link router<->router
echo "== ping Yui (192.226.4.133)"; ping -c 2 -W 1 192.226.4.133
EOF
