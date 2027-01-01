set -eu
mkdir old
cp ~/adsb-neural-rescue/src/rescue/latency_core/{batch,incremental}.so old/
sha256sum -- old/* *.uc8 *.incremental *.native >&2
sudo -n systemd-run -q --wait --pipe --collect -p User=pi -p WorkingDirectory="$PWD" -p Nice=19 -p CPUAffinity=3 -p CPUQuota=35% -p MemoryMax=1G -p RuntimeMaxSec=235 -p LimitCORE=0 -p PrivateDevices=yes -p PrivateNetwork=yes bash -ec '
gcc -O3 stream.c old/incremental.so -o prod.incremental
gcc -O3 -DBATCH stream.c old/batch.so -o prod.native
python3 measure.py "$@"' bench "$@"
