set -euo pipefail
export COPYFILE_DISABLE=1 FTLC_VERIFY_IR=1
cc=$1
"$cc" -mcpu=rpi5 -O3 check.c -o .work/check.base
"$cc" -mcpu=rpi5 -O3 check.c -flane-masks -o .work/check.ft
"$cc" -mcpu=rpi5 -O3 -flane-masks iq.c -o .work/iq.ft
tar --no-xattrs -cf - check.c -C .work check.base check.ft iq.ft |ssh -o BatchMode=yes "${ADSB_PI_HOST:?}" 'set -e
t=$(mktemp -d /dev/shm/adsb-ftopt.XXXXXXXX)
echo "$t"
cd "$t"
tar xf -
sudo -n systemd-run -q --wait --pipe --collect -p User=pi -p WorkingDirectory="$PWD" -p Nice=19 -p CPUAffinity=3 -p CPUQuota=35% -p MemoryMax=1G -p RuntimeMaxSec=40 -p LimitCORE=0 -p PrivateDevices=yes -p PrivateNetwork=yes bash -ec "gcc -O3 check.c -o gcc-ref; ./gcc-ref >ref; ./check.base >old; ./check.ft >new; cmp ref old; cmp ref new; ./iq.ft; sha256sum ref"'
