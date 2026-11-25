# Soal 1 - Tabel VLSM 192.226.0.0/16

Urutan: prefix terkecil (subnet terbesar) dulu; ukuran sama -> LAN dulu, lalu urutan tabel (link diurutkan sesuai urutan router anak di tabel).
Kebutuhan LAN = jumlah host + 1 (gateway router). Link = 2.

⭕ = subnet pada jalur Dummy-Plug -> Armisael.

| No | Subnet | Host | Butuh | Network | Prefix | Netmask | Gateway (1st) | Last usable | Broadcast | IP terpakai | Sisa |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | Quarters (Switch-Quarters, gw Rei) | quarters=500 | 501 | 192.226.0.0 | /23 | 255.255.254.0 | 192.226.0.1 | 192.226.1.254 | 192.226.1.255 | 501 | 9 |
| 2 | Comm (Switch-Comm, gw Hikari) | comm-net=200 | 201 | 192.226.2.0 | /24 | 255.255.255.0 | 192.226.2.1 | 192.226.2.254 | 192.226.2.255 | 201 | 53 |
| 3 | Hangar (Switch-Hangar, gw Yui) | hangar-crew=100 | 101 | 192.226.3.0 | /25 | 255.255.255.128 | 192.226.3.1 | 192.226.3.126 | 192.226.3.127 | 101 | 25 |
| 4 | Bunker (Switch-Bunker, gw Kensuke) | sachiel=55 | 56 | 192.226.3.128 | /26 | 255.255.255.192 | 192.226.3.129 | 192.226.3.190 | 192.226.3.191 | 56 | 6 |
| 5 | Medic (Switch-Medic, gw Maya) | medic-bay=25, pen-pen=1 | 27 | 192.226.3.192 | /27 | 255.255.255.224 | 192.226.3.193 | 192.226.3.222 | 192.226.3.223 | 27 | 3 |
| 6 | Relay (Switch-Relay, gw Kaworu) | relay-node=25 | 26 | 192.226.3.224 | /27 | 255.255.255.224 | 192.226.3.225 | 192.226.3.254 | 192.226.3.255 | 26 | 4 |
| 7 | Garden (Switch-Garden, gw Shinji) | garden-staff=14 | 15 | 192.226.4.0 | /27 | 255.255.255.224 | 192.226.4.1 | 192.226.4.30 | 192.226.4.31 | 15 | 15 |
| 8 | Dock (Switch-Dock, gw Mari) | dock-crew=12 | 13 | 192.226.4.32 | /28 | 255.255.255.240 | 192.226.4.33 | 192.226.4.46 | 192.226.4.47 | 13 | 1 |
| 9 | Lab (Switch-Lab, gw Ritsuko) ⭕ | entry-plug=3, dummy-plug=2 | 6 | 192.226.4.48 | /29 | 255.255.255.248 | 192.226.4.49 | 192.226.4.54 | 192.226.4.55 | 6 | 0 |
| 10 | Terminal (Switch-Terminal, gw Fuyutsuki) | magi-casper=1, magi-balthasar=1, magi-melchior=1 | 4 | 192.226.4.56 | /29 | 255.255.255.248 | 192.226.4.57 | 192.226.4.62 | 192.226.4.63 | 4 | 2 |
| 11 | Cage (Switch-Cage, gw Misato) | unit-01=1, unit-02=1, unit-00=1 | 4 | 192.226.4.64 | /29 | 255.255.255.248 | 192.226.4.65 | 192.226.4.70 | 192.226.4.71 | 4 | 2 |
| 12 | Dogma (Switch-Dogma, gw Toji) | lilith=1, adam=1 | 3 | 192.226.4.72 | /29 | 255.255.255.248 | 192.226.4.73 | 192.226.4.78 | 192.226.4.79 | 3 | 3 |
| 13 | Monolith (Switch-Monolith, gw Shigeru) ⭕ | zeruel=1, armisael=1 | 3 | 192.226.4.80 | /29 | 255.255.255.248 | 192.226.4.81 | 192.226.4.86 | 192.226.4.87 | 3 | 3 |
| 14 | Radar (Switch-Radar, gw Makoto) | radar-array=4 | 5 | 192.226.4.88 | /29 | 255.255.255.248 | 192.226.4.89 | 192.226.4.94 | 192.226.4.95 | 5 | 1 |
| 15 | Archive (Switch-Archive, gw Asuka) | archive-vault=1 | 2 | 192.226.4.96 | /30 | 255.255.255.252 | 192.226.4.97 | 192.226.4.98 | 192.226.4.99 | 2 | 0 |
| 16 | Intel (Switch-Intel, gw Kaji) | spy=1 | 2 | 192.226.4.100 | /30 | 255.255.255.252 | 192.226.4.101 | 192.226.4.102 | 192.226.4.103 | 2 | 0 |
| 17 | Cmd (Switch-Cmd, gw Gendo) | tokyo3-core=1 | 2 | 192.226.4.104 | /30 | 255.255.255.252 | 192.226.4.105 | 192.226.4.106 | 192.226.4.107 | 2 | 0 |
| 18 | Link Yui-Rei | 2 router | 2 | 192.226.4.108 | /30 | 255.255.255.252 | 192.226.4.109 | 192.226.4.110 | 192.226.4.111 | 2 | 0 |
| 19 | Link Gendo-Hikari | 2 router | 2 | 192.226.4.112 | /30 | 255.255.255.252 | 192.226.4.113 | 192.226.4.114 | 192.226.4.115 | 2 | 0 |
| 20 | Link Gendo-Yui | 2 router | 2 | 192.226.4.116 | /30 | 255.255.255.252 | 192.226.4.117 | 192.226.4.118 | 192.226.4.119 | 2 | 0 |
| 21 | Link Asuka-Kensuke | 2 router | 2 | 192.226.4.120 | /30 | 255.255.255.252 | 192.226.4.121 | 192.226.4.122 | 192.226.4.123 | 2 | 0 |
| 22 | Link Fuyutsuki-Maya | 2 router | 2 | 192.226.4.124 | /30 | 255.255.255.252 | 192.226.4.125 | 192.226.4.126 | 192.226.4.127 | 2 | 0 |
| 23 | Link Hikari-Kaworu | 2 router | 2 | 192.226.4.128 | /30 | 255.255.255.252 | 192.226.4.129 | 192.226.4.130 | 192.226.4.131 | 2 | 0 |
| 24 | Link Yui-Shinji | 2 router | 2 | 192.226.4.132 | /30 | 255.255.255.252 | 192.226.4.133 | 192.226.4.134 | 192.226.4.135 | 2 | 0 |
| 25 | Link Yui-Mari | 2 router | 2 | 192.226.4.136 | /30 | 255.255.255.252 | 192.226.4.137 | 192.226.4.138 | 192.226.4.139 | 2 | 0 |
| 26 | Link Asuka-Ritsuko ⭕ | 2 router | 2 | 192.226.4.140 | /30 | 255.255.255.252 | 192.226.4.141 | 192.226.4.142 | 192.226.4.143 | 2 | 0 |
| 27 | Link Gendo-Fuyutsuki | 2 router | 2 | 192.226.4.144 | /30 | 255.255.255.252 | 192.226.4.145 | 192.226.4.146 | 192.226.4.147 | 2 | 0 |
| 28 | Link Gendo-Misato | 2 router | 2 | 192.226.4.148 | /30 | 255.255.255.252 | 192.226.4.149 | 192.226.4.150 | 192.226.4.151 | 2 | 0 |
| 29 | Link Fuyutsuki-Toji | 2 router | 2 | 192.226.4.152 | /30 | 255.255.255.252 | 192.226.4.153 | 192.226.4.154 | 192.226.4.155 | 2 | 0 |
| 30 | Link Gendo-Shigeru ⭕ | 2 router | 2 | 192.226.4.156 | /30 | 255.255.255.252 | 192.226.4.157 | 192.226.4.158 | 192.226.4.159 | 2 | 0 |
| 31 | Link Shigeru-Makoto | 2 router | 2 | 192.226.4.160 | /30 | 255.255.255.252 | 192.226.4.161 | 192.226.4.162 | 192.226.4.163 | 2 | 0 |
| 32 | Link Gendo-Asuka ⭕ | 2 router | 2 | 192.226.4.164 | /30 | 255.255.255.252 | 192.226.4.165 | 192.226.4.166 | 192.226.4.167 | 2 | 0 |
| 33 | Link Gendo-Kaji | 2 router | 2 | 192.226.4.168 | /30 | 255.255.255.252 | 192.226.4.169 | 192.226.4.170 | 192.226.4.171 | 2 | 0 |

## IP tiap node (gateway = IP usable pertama, node berikutnya kiri ke kanan sesuai gambar)

| Node | Switch | IP | Netmask | Gateway |
|---|---|---|---|---|
| quarters | Switch-Quarters | 192.226.0.2/23 | 255.255.254.0 | 192.226.0.1 |
| comm-net | Switch-Comm | 192.226.2.2/24 | 255.255.255.0 | 192.226.2.1 |
| hangar-crew | Switch-Hangar | 192.226.3.2/25 | 255.255.255.128 | 192.226.3.1 |
| sachiel | Switch-Bunker | 192.226.3.130/26 | 255.255.255.192 | 192.226.3.129 |
| medic-bay | Switch-Medic | 192.226.3.194/27 | 255.255.255.224 | 192.226.3.193 |
| pen-pen | Switch-Medic | 192.226.3.195/27 | 255.255.255.224 | 192.226.3.193 |
| relay-node | Switch-Relay | 192.226.3.226/27 | 255.255.255.224 | 192.226.3.225 |
| garden-staff | Switch-Garden | 192.226.4.2/27 | 255.255.255.224 | 192.226.4.1 |
| dock-crew | Switch-Dock | 192.226.4.34/28 | 255.255.255.240 | 192.226.4.33 |
| entry-plug | Switch-Lab | 192.226.4.50/29 | 255.255.255.248 | 192.226.4.49 |
| dummy-plug | Switch-Lab | 192.226.4.51/29 | 255.255.255.248 | 192.226.4.49 |
| magi-casper | Switch-Terminal | 192.226.4.58/29 | 255.255.255.248 | 192.226.4.57 |
| magi-balthasar | Switch-Terminal | 192.226.4.59/29 | 255.255.255.248 | 192.226.4.57 |
| magi-melchior | Switch-Terminal | 192.226.4.60/29 | 255.255.255.248 | 192.226.4.57 |
| unit-01 | Switch-Cage | 192.226.4.66/29 | 255.255.255.248 | 192.226.4.65 |
| unit-02 | Switch-Cage | 192.226.4.67/29 | 255.255.255.248 | 192.226.4.65 |
| unit-00 | Switch-Cage | 192.226.4.68/29 | 255.255.255.248 | 192.226.4.65 |
| lilith | Switch-Dogma | 192.226.4.74/29 | 255.255.255.248 | 192.226.4.73 |
| adam | Switch-Dogma | 192.226.4.75/29 | 255.255.255.248 | 192.226.4.73 |
| zeruel | Switch-Monolith | 192.226.4.82/29 | 255.255.255.248 | 192.226.4.81 |
| armisael | Switch-Monolith | 192.226.4.83/29 | 255.255.255.248 | 192.226.4.81 |
| radar-array | Switch-Radar | 192.226.4.90/29 | 255.255.255.248 | 192.226.4.89 |
| archive-vault | Switch-Archive | 192.226.4.98/30 | 255.255.255.252 | 192.226.4.97 |
| spy | Switch-Intel | 192.226.4.102/30 | 255.255.255.252 | 192.226.4.101 |
| tokyo3-core | Switch-Cmd | 192.226.4.106/30 | 255.255.255.252 | 192.226.4.105 |

## IP tiap interface router

| Router | Interface | IP | Ke |
|---|---|---|---|
| Gendo | eth0 | dhcp | NAT1 |
| Gendo | eth1 | 192.226.4.117/30 | link ke Yui |
| Gendo | eth2 | 192.226.4.113/30 | link ke Hikari |
| Gendo | eth3 | 192.226.4.165/30 | link ke Asuka |
| Gendo | eth4 | 192.226.4.169/30 | link ke Kaji |
| Gendo | eth5 | 192.226.4.149/30 | link ke Misato |
| Gendo | eth6 | 192.226.4.157/30 | link ke Shigeru |
| Gendo | eth7 | 192.226.4.145/30 | link ke Fuyutsuki |
| Gendo | eth8 | 192.226.4.105/30 | Switch-Cmd |
| Yui | eth0 | 192.226.4.118/30 | uplink ke Gendo |
| Yui | eth1 | 192.226.3.1/25 | Switch-Hangar |
| Yui | eth2 | 192.226.4.137/30 | link ke Mari |
| Yui | eth3 | 192.226.4.109/30 | link ke Rei |
| Yui | eth4 | 192.226.4.133/30 | link ke Shinji |
| Rei | eth0 | 192.226.4.110/30 | uplink ke Yui |
| Rei | eth1 | 192.226.0.1/23 | Switch-Quarters |
| Shinji | eth0 | 192.226.4.134/30 | uplink ke Yui |
| Shinji | eth1 | 192.226.4.1/27 | Switch-Garden |
| Mari | eth0 | 192.226.4.138/30 | uplink ke Yui |
| Mari | eth1 | 192.226.4.33/28 | Switch-Dock |
| Hikari | eth0 | 192.226.4.114/30 | uplink ke Gendo |
| Hikari | eth1 | 192.226.4.129/30 | link ke Kaworu |
| Hikari | eth2 | 192.226.2.1/24 | Switch-Comm |
| Kaworu | eth0 | 192.226.4.130/30 | uplink ke Hikari |
| Kaworu | eth1 | 192.226.3.225/27 | Switch-Relay |
| Asuka | eth0 | 192.226.4.166/30 | uplink ke Gendo |
| Asuka | eth1 | 192.226.4.97/30 | Switch-Archive |
| Asuka | eth2 | 192.226.4.141/30 | link ke Ritsuko |
| Asuka | eth3 | 192.226.4.121/30 | link ke Kensuke |
| Kensuke | eth0 | 192.226.4.122/30 | uplink ke Asuka |
| Kensuke | eth1 | 192.226.3.129/26 | Switch-Bunker |
| Ritsuko | eth0 | 192.226.4.142/30 | uplink ke Asuka |
| Ritsuko | eth1 | 192.226.4.49/29 | Switch-Lab |
| Kaji | eth0 | 192.226.4.170/30 | uplink ke Gendo |
| Kaji | eth1 | 192.226.4.101/30 | Switch-Intel |
| Misato | eth0 | 192.226.4.150/30 | uplink ke Gendo |
| Misato | eth1 | 192.226.4.65/29 | Switch-Cage |
| Shigeru | eth0 | 192.226.4.158/30 | uplink ke Gendo |
| Shigeru | eth1 | 192.226.4.81/29 | Switch-Monolith |
| Shigeru | eth2 | 192.226.4.161/30 | link ke Makoto |
| Makoto | eth0 | 192.226.4.162/30 | uplink ke Shigeru |
| Makoto | eth1 | 192.226.4.89/29 | Switch-Radar |
| Fuyutsuki | eth0 | 192.226.4.146/30 | uplink ke Gendo |
| Fuyutsuki | eth1 | 192.226.4.57/29 | Switch-Terminal |
| Fuyutsuki | eth2 | 192.226.4.125/30 | link ke Maya |
| Fuyutsuki | eth3 | 192.226.4.153/30 | link ke Toji |
| Maya | eth0 | 192.226.4.126/30 | uplink ke Fuyutsuki |
| Maya | eth1 | 192.226.3.193/27 | Switch-Medic |
| Toji | eth0 | 192.226.4.154/30 | uplink ke Fuyutsuki |
| Toji | eth1 | 192.226.4.73/29 | Switch-Dogma |
