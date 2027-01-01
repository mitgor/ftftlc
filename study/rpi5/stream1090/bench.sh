set -euo pipefail
export COPYFILE_DISABLE=1
n=$1
keys=$2
shift 2
[[ $n =~ ^[1-6]$ && $keys =~ ^(incremental|native|incremental,native)$ ]] || exit 2
for mode in "$@"; do [[ $mode =~ ^[a-zA-Z0-9_]+$ ]] || exit 2; done
files=()
for f in "$@"; do files+=("$f.incremental" "$f.native");done
cp .work/input/experiments/ftftlc-pi5/stream.c .work/input/readsb/contrib/stream1090-native/{native,incremental}.h .work/
tar --no-xattrs -cf - measure.py pi.sh -C .work stream.c native.h incremental.h "${files[@]}" fresh-00{0,1,2,3,4,5}.uc8 | ssh -o BatchMode=yes "${ADSB_PI_HOST:?}" "set -e; t=\$(mktemp -d /dev/shm/adsb-ftopt.XXXXXXXX); echo \$t >&2;cd \$t;tar xf -;bash pi.sh $n $keys prod $*"
