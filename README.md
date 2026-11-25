# Praktikum Modul 5 Jarkom 2026: Operation Geofront

Prefix kelompok: **192.226.0.0/16**. Image: `ardhptr21/debinet:latest`.

Isi tiap folder `soalN/` = script yang dijalankan di node bernama sama
(`gendo.sh` di Gendo, `lilith.sh` di Lilith, dst). Salin ke `/root/<nama>.sh` lalu `bash /root/<nama>.sh`.
Semua script **idempotent** (`ip addr flush` + `ip route replace` + `iptables -C || -A`), jadi aman dijalankan berulang (berguna untuk soal 20).

```
README.md
soal1/  vlsm.md (tabel VLSM), tree.txt (pohon IP)
soal2/  <router>.sh (IP + ip_forward, 17 router), ping_links.sh
soal3/  <router>.sh (soal 2 + routing statis), armisael/lilith/sachiel/comm-net.sh (IP sementara), test_armisael.sh
soal4/  gendo.sh (soal 2-3 + NAT), dns.sh (semua node), test_internet.sh
soal5/  gendo.sh  <- gendo.sh FINAL (soal 2-5), test.sh
soal6/  <node>.sh (IP statis persisten, 25 node non-router)
soal7/  magi-*.sh (iptables + netcat-traditional + listener), lilith.sh (kirim pesan)
soal8/  pen-pen.sh, tokyo3-core.sh (layanan), lilith.sh (uji)
soal9/  shigeru.sh (diagnosa + perbaikan break_routing.sh), test.sh
soal10/ misato.sh, gendo.sh (diagnosa + perbaikan break_nat.sh), test.sh
```

## Urutan pengerjaan

| Soal | Jalankan di | Script |
|---|---|---|
| 2 | 17 router | `soal2/<router>.sh`, lalu `soal2/ping_links.sh <router>` |
| 3 | 17 router | `soal3/<router>.sh` (sudah mencakup soal 2). Armisael, Lilith, Sachiel, Comm-Net: `soal3/<node>.sh`. Di Armisael: `soal3/test_armisael.sh` |
| 4 | Gendo, lalu **semua node** | `soal4/gendo.sh`, lalu `soal4/dns.sh` di setiap node. Uji: `soal4/test_internet.sh` di Armisael & Lilith |
| 5 | Gendo | `soal5/gendo.sh` (simpan sebagai `/root/gendo.sh`) |
| 6 | 25 node non-router | `soal6/<node>.sh` |
| 7 | 3 MAGI, lalu Lilith | `soal7/magi-*.sh`, lalu `soal7/lilith.sh`; lihat `/root/nc_<port>.log` di tiap MAGI |
| 8 | Pen-Pen, Tokyo3-Core, Lilith | `soal8/pen-pen.sh`, `soal8/tokyo3-core.sh`, lalu `soal8/lilith.sh` |
| 9 | Shigeru | `break_routing.sh` dari asisten, lalu `soal9/shigeru.sh`; uji `soal9/test.sh` di Lilith |
| 10 | Misato & Gendo | `break_nat.sh` dari asisten di keduanya, lalu `soal10/misato.sh` dan `soal10/gendo.sh`; uji `soal10/test.sh` di Unit-01 |

> Gendo eth0 ke NAT1 memakai DHCP. Paling aman set juga lewat GNS3 *Edit network configuration*:
> `auto eth0` / `iface eth0 inet dhcp`. Script mencoba `dhclient`/`udhcpc` bila eth0 belum punya IP.

## Topologi (pohon router)

```
NAT1
 └─ Gendo ── Switch-Cmd (Tokyo3-Core)
     ├─ Yui ── Switch-Hangar
     │   ├─ Rei ── Switch-Quarters
     │   ├─ Shinji ── Switch-Garden
     │   └─ Mari ── Switch-Dock
     ├─ Hikari ── Switch-Comm
     │   └─ Kaworu ── Switch-Relay
     ├─ Asuka ── Switch-Archive
     │   ├─ Kensuke ── Switch-Bunker (Sachiel)
     │   └─ Ritsuko ── Switch-Lab (Entry-Plug, Dummy-Plug)
     ├─ Kaji ── Switch-Intel (Spy)
     ├─ Misato ── Switch-Cage (Unit-01, Unit-02, Unit-00)
     ├─ Shigeru ── Switch-Monolith (Zeruel, Armisael)
     │   └─ Makoto ── Switch-Radar
     └─ Fuyutsuki ── Switch-Terminal (Casper, Balthasar, Melchior)
         ├─ Maya ── Switch-Medic (Medic-Bay, Pen-Pen)
         └─ Toji ── Switch-Dogma (Lilith, Adam)
```

Konvensi interface router: **eth0 = uplink** (Gendo: eth0 = NAT1), **eth1 = LAN**, **eth2+ = link ke router anak**.
Sambungkan kabel di GNS3 sesuai tabel berikut.

| Router | Interface | IP | Ke |
|---|---|---|---|
| Gendo | eth0 | dhcp | NAT1 |
| Gendo | eth1 | 192.226.4.105/30 | Switch-Cmd |
| Gendo | eth2 | 192.226.4.117/30 | link ke Yui |
| Gendo | eth3 | 192.226.4.113/30 | link ke Hikari |
| Gendo | eth4 | 192.226.4.165/30 | link ke Asuka |
| Gendo | eth5 | 192.226.4.169/30 | link ke Kaji |
| Gendo | eth6 | 192.226.4.149/30 | link ke Misato |
| Gendo | eth7 | 192.226.4.157/30 | link ke Shigeru |
| Gendo | eth8 | 192.226.4.145/30 | link ke Fuyutsuki |
| Yui | eth0 | 192.226.4.118/30 | uplink ke Gendo |
| Yui | eth1 | 192.226.3.1/25 | Switch-Hangar |
| Yui | eth2 | 192.226.4.109/30 | link ke Rei |
| Yui | eth3 | 192.226.4.133/30 | link ke Shinji |
| Yui | eth4 | 192.226.4.137/30 | link ke Mari |
| Rei | eth0 | 192.226.4.110/30 | uplink ke Yui |
| Rei | eth1 | 192.226.0.1/23 | Switch-Quarters |
| Shinji | eth0 | 192.226.4.134/30 | uplink ke Yui |
| Shinji | eth1 | 192.226.4.1/27 | Switch-Garden |
| Mari | eth0 | 192.226.4.138/30 | uplink ke Yui |
| Mari | eth1 | 192.226.4.33/28 | Switch-Dock |
| Hikari | eth0 | 192.226.4.114/30 | uplink ke Gendo |
| Hikari | eth1 | 192.226.2.1/24 | Switch-Comm |
| Hikari | eth2 | 192.226.4.129/30 | link ke Kaworu |
| Kaworu | eth0 | 192.226.4.130/30 | uplink ke Hikari |
| Kaworu | eth1 | 192.226.3.225/27 | Switch-Relay |
| Asuka | eth0 | 192.226.4.166/30 | uplink ke Gendo |
| Asuka | eth1 | 192.226.4.97/30 | Switch-Archive |
| Asuka | eth2 | 192.226.4.121/30 | link ke Kensuke |
| Asuka | eth3 | 192.226.4.141/30 | link ke Ritsuko |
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

## Soal 1: VLSM

Aturan:
- Kebutuhan LAN = jumlah host + 1 (gateway router); link antar-router = 2 IP (/30).
- Prefix = prefix terkecil yang muat (2^(32-p) - 2 >= kebutuhan).
- Urutan alokasi: subnet terbesar dulu. Kalau ukurannya sama: LAN dulu, baru link, lalu urutan tabel.
  Link diurutkan menurut urutan router anaknya di tabel host (Rei, Hikari, Yui, Kensuke, ...).
- Gateway = IP usable pertama; node mendapat IP berikutnya dari kiri ke kanan sesuai gambar
  (Switch-Medic: **Medic-Bay .194, Pen-Pen .195** karena di gambar Medic-Bay ada di kiri).

Total terpakai 192.226.0.0 - 192.226.4.171 (1188 alamat, muat di satu /21).
⭕ = subnet di jalur **Dummy-Plug → Armisael** (Lab → Asuka-Ritsuko → Gendo-Asuka → Gendo-Shigeru → Monolith).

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

### Contoh hitungan satu subnet: Switch-Bunker (Sachiel = 55)

1. Kebutuhan = 55 host + 1 gateway (Kensuke) = **56 IP**.
2. /27 → 2^5 - 2 = 30 (kurang); /26 → 2^6 - 2 = **62 ≥ 56** → prefix **/26**, netmask 255.255.255.192.
3. Alokasi berikutnya yang kosong setelah Hangar (192.226.3.0/25) adalah **192.226.3.128**, dan alamat itu kelipatan 64 sehingga sah untuk /26.
4. Network 192.226.3.128, gateway 192.226.3.129 (Kensuke eth1), Sachiel 192.226.3.130,
   usable terakhir 192.226.3.190, broadcast 192.226.3.191.
5. Terpakai 56, sisa 62 - 56 = **6**.

### Pohon IP

```
Pohon VLSM 192.226.0.0/16  ((..)) = subnet jalur Dummy-Plug -> Armisael

192.226.0.0/16
├── 192.226.0.0/17
│   ├── 192.226.0.0/18
│   │   ├── 192.226.0.0/19
│   │   │   ├── 192.226.0.0/20
│   │   │   │   ├── 192.226.0.0/21
│   │   │   │   │   ├── 192.226.0.0/22
│   │   │   │   │   │   ├── 192.226.0.0/23  = Quarters
│   │   │   │   │   │   └── 192.226.2.0/23
│   │   │   │   │   │       ├── 192.226.2.0/24  = Comm
│   │   │   │   │   │       └── 192.226.3.0/24
│   │   │   │   │   │           ├── 192.226.3.0/25  = Hangar
│   │   │   │   │   │           └── 192.226.3.128/25
│   │   │   │   │   │               ├── 192.226.3.128/26  = Bunker
│   │   │   │   │   │               └── 192.226.3.192/26
│   │   │   │   │   │                   ├── 192.226.3.192/27  = Medic
│   │   │   │   │   │                   └── 192.226.3.224/27  = Relay
│   │   │   │   │   └── 192.226.4.0/22
│   │   │   │   │       ├── 192.226.4.0/23
│   │   │   │   │       │   ├── 192.226.4.0/24
│   │   │   │   │       │   │   ├── 192.226.4.0/25
│   │   │   │   │       │   │   │   ├── 192.226.4.0/26
│   │   │   │   │       │   │   │   │   ├── 192.226.4.0/27  = Garden
│   │   │   │   │       │   │   │   │   └── 192.226.4.32/27
│   │   │   │   │       │   │   │   │       ├── 192.226.4.32/28  = Dock
│   │   │   │   │       │   │   │   │       └── 192.226.4.48/28
│   │   │   │   │       │   │   │   │           ├── 192.226.4.48/29  = Lab   (( LINGKARAN: jalur Dummy-Plug -> Armisael ))
│   │   │   │   │       │   │   │   │           └── 192.226.4.56/29  = Terminal
│   │   │   │   │       │   │   │   └── 192.226.4.64/26
│   │   │   │   │       │   │   │       ├── 192.226.4.64/27
│   │   │   │   │       │   │   │       │   ├── 192.226.4.64/28
│   │   │   │   │       │   │   │       │   │   ├── 192.226.4.64/29  = Cage
│   │   │   │   │       │   │   │       │   │   └── 192.226.4.72/29  = Dogma
│   │   │   │   │       │   │   │       │   └── 192.226.4.80/28
│   │   │   │   │       │   │   │       │       ├── 192.226.4.80/29  = Monolith   (( LINGKARAN: jalur Dummy-Plug -> Armisael ))
│   │   │   │   │       │   │   │       │       └── 192.226.4.88/29  = Radar
│   │   │   │   │       │   │   │       └── 192.226.4.96/27
│   │   │   │   │       │   │   │           ├── 192.226.4.96/28
│   │   │   │   │       │   │   │           │   ├── 192.226.4.96/29
│   │   │   │   │       │   │   │           │   │   ├── 192.226.4.96/30  = Archive
│   │   │   │   │       │   │   │           │   │   └── 192.226.4.100/30  = Intel
│   │   │   │   │       │   │   │           │   └── 192.226.4.104/29
│   │   │   │   │       │   │   │           │       ├── 192.226.4.104/30  = Cmd
│   │   │   │   │       │   │   │           │       └── 192.226.4.108/30  = Link Yui-Rei
│   │   │   │   │       │   │   │           └── 192.226.4.112/28
│   │   │   │   │       │   │   │               ├── 192.226.4.112/29
│   │   │   │   │       │   │   │               │   ├── 192.226.4.112/30  = Link Gendo-Hikari
│   │   │   │   │       │   │   │               │   └── 192.226.4.116/30  = Link Gendo-Yui
│   │   │   │   │       │   │   │               └── 192.226.4.120/29
│   │   │   │   │       │   │   │                   ├── 192.226.4.120/30  = Link Asuka-Kensuke
│   │   │   │   │       │   │   │                   └── 192.226.4.124/30  = Link Fuyutsuki-Maya
│   │   │   │   │       │   │   └── 192.226.4.128/25
│   │   │   │   │       │   │       ├── 192.226.4.128/26
│   │   │   │   │       │   │       │   ├── 192.226.4.128/27
│   │   │   │   │       │   │       │   │   ├── 192.226.4.128/28
│   │   │   │   │       │   │       │   │   │   ├── 192.226.4.128/29
│   │   │   │   │       │   │       │   │   │   │   ├── 192.226.4.128/30  = Link Hikari-Kaworu
│   │   │   │   │       │   │       │   │   │   │   └── 192.226.4.132/30  = Link Yui-Shinji
│   │   │   │   │       │   │       │   │   │   └── 192.226.4.136/29
│   │   │   │   │       │   │       │   │   │       ├── 192.226.4.136/30  = Link Yui-Mari
│   │   │   │   │       │   │       │   │   │       └── 192.226.4.140/30  = Link Asuka-Ritsuko   (( LINGKARAN: jalur Dummy-Plug -> Armisael ))
│   │   │   │   │       │   │       │   │   └── 192.226.4.144/28
│   │   │   │   │       │   │       │   │       ├── 192.226.4.144/29
│   │   │   │   │       │   │       │   │       │   ├── 192.226.4.144/30  = Link Gendo-Fuyutsuki
│   │   │   │   │       │   │       │   │       │   └── 192.226.4.148/30  = Link Gendo-Misato
│   │   │   │   │       │   │       │   │       └── 192.226.4.152/29
│   │   │   │   │       │   │       │   │           ├── 192.226.4.152/30  = Link Fuyutsuki-Toji
│   │   │   │   │       │   │       │   │           └── 192.226.4.156/30  = Link Gendo-Shigeru   (( LINGKARAN: jalur Dummy-Plug -> Armisael ))
│   │   │   │   │       │   │       │   └── 192.226.4.160/27
│   │   │   │   │       │   │       │       ├── 192.226.4.160/28
│   │   │   │   │       │   │       │       │   ├── 192.226.4.160/29
│   │   │   │   │       │   │       │       │   │   ├── 192.226.4.160/30  = Link Shigeru-Makoto
│   │   │   │   │       │   │       │       │   │   └── 192.226.4.164/30  = Link Gendo-Asuka   (( LINGKARAN: jalur Dummy-Plug -> Armisael ))
│   │   │   │   │       │   │       │       │   └── 192.226.4.168/29
│   │   │   │   │       │   │       │       │       ├── 192.226.4.168/30  = Link Gendo-Kaji
│   │   │   │   │       │   │       │       │       └── 192.226.4.172/30  (free)
│   │   │   │   │       │   │       │       └── 192.226.4.176/28  (free)
│   │   │   │   │       │   │       └── 192.226.4.192/26  (free)
│   │   │   │   │       │   └── 192.226.5.0/24  (free)
│   │   │   │   │       └── 192.226.6.0/23  (free)
│   │   │   │   └── 192.226.8.0/21  (free)
│   │   │   └── 192.226.16.0/20  (free)
│   │   └── 192.226.32.0/19  (free)
│   └── 192.226.64.0/18  (free)
└── 192.226.128.0/17  (free)
```

## Soal 2: IP dan IP forwarding

`soal2/<router>.sh` menulis `/etc/network/interfaces` (Gendo: `eth0 inet dhcp`, interface lain `inet static` + address/netmask),
lalu langsung menerapkan IP yang sama dengan `ip addr` agar tidak perlu restart, dan menyalakan `net.ipv4.ip_forward=1`.
Isi heredoc itu juga bisa ditempel ke GNS3 *Edit network configuration*.
Bukti: `ip -br a` di tiap router dan `bash ping_links.sh <router>` (ping ujung-ujung link).

## Soal 3: Routing statis (diringkas)

Router selain Gendo: 1 default route ke atas + rute untuk subnet di bawahnya. Gendo: default ke NAT1 (DHCP) + rute per cabang.
Ringkasan: **Monolith 192.226.4.80/29 + Radar 192.226.4.88/29 = 192.226.4.80/28** (cabang Shigeru) adalah satu-satunya
kumpulan subnet satu cabang yang tepat bergabung menjadi satu CIDR. Pasangan lain tidak sejajar (mis. 4.132/30 + 4.136/30 bukan /29 yang valid).

| Router | Tujuan | Via |
|---|---|---|
| Gendo | default | NAT1 (DHCP) |
| Gendo | 192.226.0.0/23 | 192.226.4.118 (Yui) |
| Gendo | 192.226.3.0/25 | 192.226.4.118 (Yui) |
| Gendo | 192.226.4.0/27 | 192.226.4.118 (Yui) |
| Gendo | 192.226.4.32/28 | 192.226.4.118 (Yui) |
| Gendo | 192.226.4.108/30 | 192.226.4.118 (Yui) |
| Gendo | 192.226.4.132/30 | 192.226.4.118 (Yui) |
| Gendo | 192.226.4.136/30 | 192.226.4.118 (Yui) |
| Gendo | 192.226.2.0/24 | 192.226.4.114 (Hikari) |
| Gendo | 192.226.3.224/27 | 192.226.4.114 (Hikari) |
| Gendo | 192.226.4.128/30 | 192.226.4.114 (Hikari) |
| Gendo | 192.226.3.128/26 | 192.226.4.166 (Asuka) |
| Gendo | 192.226.4.48/29 | 192.226.4.166 (Asuka) |
| Gendo | 192.226.4.96/30 | 192.226.4.166 (Asuka) |
| Gendo | 192.226.4.120/30 | 192.226.4.166 (Asuka) |
| Gendo | 192.226.4.140/30 | 192.226.4.166 (Asuka) |
| Gendo | 192.226.4.100/30 | 192.226.4.170 (Kaji) |
| Gendo | 192.226.4.64/29 | 192.226.4.150 (Misato) |
| Gendo | 192.226.4.80/28 | 192.226.4.158 (Shigeru) |
| Gendo | 192.226.4.160/30 | 192.226.4.158 (Shigeru) |
| Gendo | 192.226.3.192/27 | 192.226.4.146 (Fuyutsuki) |
| Gendo | 192.226.4.56/29 | 192.226.4.146 (Fuyutsuki) |
| Gendo | 192.226.4.72/29 | 192.226.4.146 (Fuyutsuki) |
| Gendo | 192.226.4.124/30 | 192.226.4.146 (Fuyutsuki) |
| Gendo | 192.226.4.152/30 | 192.226.4.146 (Fuyutsuki) |
| Yui | default | (uplink) |
| Yui | 192.226.0.0/23 | 192.226.4.110 (Rei) |
| Yui | 192.226.4.0/27 | 192.226.4.134 (Shinji) |
| Yui | 192.226.4.32/28 | 192.226.4.138 (Mari) |
| Rei | default | (uplink) |
| Shinji | default | (uplink) |
| Mari | default | (uplink) |
| Hikari | default | (uplink) |
| Hikari | 192.226.3.224/27 | 192.226.4.130 (Kaworu) |
| Kaworu | default | (uplink) |
| Asuka | default | (uplink) |
| Asuka | 192.226.3.128/26 | 192.226.4.122 (Kensuke) |
| Asuka | 192.226.4.48/29 | 192.226.4.142 (Ritsuko) |
| Kensuke | default | (uplink) |
| Ritsuko | default | (uplink) |
| Kaji | default | (uplink) |
| Misato | default | (uplink) |
| Shigeru | default | (uplink) |
| Shigeru | 192.226.4.88/29 | 192.226.4.162 (Makoto) |
| Makoto | default | (uplink) |
| Fuyutsuki | default | (uplink) |
| Fuyutsuki | 192.226.3.192/27 | 192.226.4.126 (Maya) |
| Fuyutsuki | 192.226.4.72/29 | 192.226.4.154 (Toji) |
| Maya | default | (uplink) |
| Toji | default | (uplink) |

## Soal 4: NAT dan DNS

- `iptables -t nat -A POSTROUTING -s 192.226.0.0/16 -o eth0 -j MASQUERADE` di Gendo.
  MASQUERADE mengambil IP eth0 saat paket keluar, jadi tidak perlu diubah walaupun IP dari NAT1 berganti.
  Rule hanya mengenai paket dari prefix internal yang **keluar lewat eth0**, sehingga traffic antar-LAN tetap membawa IP asli.
- `soal4/dns.sh` di semua node mengisi `/etc/resolv.conf` (8.8.8.8, cadangan 192.168.122.1 = DNS NAT1).
- Bukti: `ping 8.8.8.8` dan `ping deb.debian.org` dari Armisael & Lilith, lalu `iptables -t nat -L POSTROUTING -n -v` di Gendo.

## Soal 5: Firewall Gendo

Policy INPUT dan FORWARD = DROP, dengan izin:
- `lo`, DHCP dari NAT1 (udp 67→68)
- (a) `ESTABLISHED,RELATED` di INPUT & FORWARD
- (b) `! -i eth0 -s 192.226.0.0/16 -o eth0` (internal ke internet)
- (c) `! -i eth0 -s 192.226.0.0/16 -d 192.226.0.0/16 ! -o eth0` (antar-LAN)
- (d) `! -i eth0 -s 192.226.0.0/16` di INPUT (internal ke Gendo)

Koneksi baru dari sisi NAT1 tidak cocok dengan rule mana pun, sehingga jatuh ke policy DROP. Bukti: `iptables -S`, dan ping 8.8.8.8 dari Armisael.

## Soal 6: IP statis node

`soal6/<node>.sh` menulis `/etc/network/interfaces` (GNS3 menyimpan `/etc/network` secara persisten dan menjalankan `ifup` saat boot)
lalu langsung menerapkan IP, gateway, dan resolv.conf. Bukti di Unit-01: `ip -br a` dan `ping 192.226.4.65`.

| Node | Switch | IP | Gateway |
|---|---|---|---|
| quarters | Switch-Quarters | 192.226.0.2/23 | 192.226.0.1 |
| comm-net | Switch-Comm | 192.226.2.2/24 | 192.226.2.1 |
| hangar-crew | Switch-Hangar | 192.226.3.2/25 | 192.226.3.1 |
| sachiel | Switch-Bunker | 192.226.3.130/26 | 192.226.3.129 |
| medic-bay | Switch-Medic | 192.226.3.194/27 | 192.226.3.193 |
| pen-pen | Switch-Medic | 192.226.3.195/27 | 192.226.3.193 |
| relay-node | Switch-Relay | 192.226.3.226/27 | 192.226.3.225 |
| garden-staff | Switch-Garden | 192.226.4.2/27 | 192.226.4.1 |
| dock-crew | Switch-Dock | 192.226.4.34/28 | 192.226.4.33 |
| entry-plug | Switch-Lab | 192.226.4.50/29 | 192.226.4.49 |
| dummy-plug | Switch-Lab | 192.226.4.51/29 | 192.226.4.49 |
| magi-casper | Switch-Terminal | 192.226.4.58/29 | 192.226.4.57 |
| magi-balthasar | Switch-Terminal | 192.226.4.59/29 | 192.226.4.57 |
| magi-melchior | Switch-Terminal | 192.226.4.60/29 | 192.226.4.57 |
| unit-01 | Switch-Cage | 192.226.4.66/29 | 192.226.4.65 |
| unit-02 | Switch-Cage | 192.226.4.67/29 | 192.226.4.65 |
| unit-00 | Switch-Cage | 192.226.4.68/29 | 192.226.4.65 |
| lilith | Switch-Dogma | 192.226.4.74/29 | 192.226.4.73 |
| adam | Switch-Dogma | 192.226.4.75/29 | 192.226.4.73 |
| zeruel | Switch-Monolith | 192.226.4.82/29 | 192.226.4.81 |
| armisael | Switch-Monolith | 192.226.4.83/29 | 192.226.4.81 |
| radar-array | Switch-Radar | 192.226.4.90/29 | 192.226.4.89 |
| archive-vault | Switch-Archive | 192.226.4.98/30 | 192.226.4.97 |
| spy | Switch-Intel | 192.226.4.102/30 | 192.226.4.101 |
| tokyo3-core | Switch-Cmd | 192.226.4.106/30 | 192.226.4.105 |

## Soal 7: MAGI

`/root/magi-*.sh`: `apt-get install iptables netcat-traditional`, lalu listener di dalam loop
(`while true; do nc.traditional -l -p PORT >> /root/nc_PORT.log; done`). Casper: 5000, Balthasar: 5000 & 5001, Melchior: 5000.
Di Lilith jalankan `soal7/lilith.sh`, lalu `cat /root/nc_5000.log` (dan `nc_5001.log` di Balthasar).

## Soal 8: Pen-Pen dan Tokyo3-Core

Port 80 menjawab `Welcome to $(hostname)`, Tokyo3-Core:8080 menjawab `syifa imutz`.
`soal8/lilith.sh` menguji ketiga port dan port 22. Port yang tidak punya listener dijawab RST oleh kernel,
jadi nc langsung keluar dengan *Connection refused* (exit ≠ 0, durasi sekitar 0 detik), bukan menunggu timeout `-w 3`.

## Soal 9: break_routing.sh di Shigeru

Gejala: Armisael bisa ping gateway sendiri (Shigeru eth1), tapi Lilith tidak mendapat balasan. Berarti LAN Monolith masih sehat,
dan yang rusak ada di jalur **forwarding/routing** Shigeru (jalur pergi atau jalur balik).
`soal9/shigeru.sh` menyimpan kondisi rusak ke `/root/soal9_before.txt` **sebelum** memperbaiki, lalu mengembalikan:

| Kemungkinan sabotase | Kenapa gejalanya begitu | Perbaikan di script |
|---|---|---|
| `ip_forward=0` | Shigeru masih menjawab ping ke dirinya sendiri, tapi tidak meneruskan paket | `ip_forward=1` |
| default route dihapus / diganti ke next-hop salah | balasan Armisael ke Lilith (192.226.4.74) tidak tahu jalan pulang | `ip route replace default via 192.226.4.157` |
| rute blackhole/unreachable/prohibit ke Dogma, atau `ip rule` + tabel lain | hanya tujuan tertentu yang "hilang" | hapus rute statis & ip rule non-default, pasang ulang |
| `rp_filter=1` + rute asimetris | balasan dibuang karena dianggap spoof | `rp_filter=0` |
| iptables FORWARD DROP / rule DROP icmp / SNAT aneh | paket dibuang atau diubah saat diteruskan | flush semua tabel, policy ACCEPT (Shigeru belum punya rule sebelum soal 18) |
| interface down / IP salah / MTU / tc netem | link ke Gendo putus atau paket hilang | `setip` ulang, MTU 1500, hapus qdisc |

Setelah dijalankan, script menampilkan `diff before after`. Penyebab sebenarnya ada di diff itu, dan itulah yang dijelaskan di laporan.
Bukti: `ping 192.226.4.83` dari Lilith.

## Soal 10: break_nat.sh di Misato & Gendo

Gejala: Cage tidak bisa ke 8.8.8.8, Cage ke Lilith normal, Spy (Intel) normal.
Artinya routing dan forwarding antar-LAN tidak rusak. Yang rusak adalah **terjemahan alamat untuk traffic Cage yang keluar ke internet**.
Pola yang cocok: di Gendo, rule NAT/FORWARD diubah supaya tidak lagi mengenai source 192.226.4.64/29
(mis. `RETURN`/`ACCEPT` tanpa NAT untuk Cage, atau MASQUERADE yang -s nya dipersempit), dan/atau di Misato ditambahkan
SNAT/MASQUERADE yang mengubah source Cage menjadi alamat yang tidak dikenali Gendo sebagai internal,
sehingga Gendo tidak menerjemahkannya atau FORWARD (b) menolaknya.
Spy lewat Kaji yang tidak disabotase dan tidak cocok dengan rule rusak di Gendo, jadi tetap normal. Antar-LAN tidak keluar eth0, jadi tidak terkena NAT.

Perbaikan:
- `soal10/misato.sh`: menyimpan kondisi rusak ke `/root/soal10_before.txt`, flush seluruh tabel iptables (Misato **tidak boleh** NAT), pasang ulang IP dan rute.
- `soal10/gendo.sh`: menyimpan kondisi rusak, flush, lalu memasang ulang konfigurasi final soal 2-5 dan `conntrack -F` (entri NAT lama bisa nyangkut).

**Alamat sumber diterjemahkan hanya di Gendo** (MASQUERADE keluar eth0). Bukti: `ping 8.8.8.8` dari Unit-01,
dan di Gendo `iptables -t nat -L POSTROUTING -n -v` (counter naik) serta `conntrack -L -p icmp`.
