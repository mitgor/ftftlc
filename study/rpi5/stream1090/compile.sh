set -eu
cc=$1
out=$2
shift 2
s=.work/input/readsb/contrib/stream1090-native
for f in incremental native;do
 flag=
 if [ "$f" = native ];then flag=-DBATCH;fi
 "$cc" -mcpu=rpi5 -O3 -std=c++20 -DSTATS_ENABLED=0 -DSTREAM1090_MIN_SNR=2.5 -DSTREAM1090_PREAMBLE_GATE=1 -DSTREAM1090_PREAMBLE_THRESHOLD=1.2 -I"$s" $flag "$s/$f.cpp" .work/input/experiments/ftftlc-pi5/stream.c "$@" -o ".work/$out.$f"
done
