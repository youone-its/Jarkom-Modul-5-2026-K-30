cat > soal_2_2.sh << 'EOF'
#!/bin/bash
# Soal 2 - Kensuke: ping ujung lain tiap link router<->router
echo "== ping Asuka (192.226.4.121)"; ping -c 2 -W 1 192.226.4.121
EOF
