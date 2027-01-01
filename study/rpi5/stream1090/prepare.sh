set -euo pipefail
repo=${1:?pass readsb-dsp checkout}
mkdir .work
mkdir -p .work/dev/build .work/input
cp -R ../../../{src,build.sh,LICENSE,checksums.txt} .work/dev/
cp ../../../build/ftlc-a64-macos .work/dev/build/
git -C "$repo" archive 96fddb39f35ae1de228dfc2cef8b7477541fb290 experiments/ftftlc-pi5 readsb/contrib/stream1090-native |tar xf - -C .work/input
cp "$repo"/experiments/ftftlc-pi5/.work/fresh-00{0,1,2,3,4,5}.uc8 .work/
(cd .work; grep '  fresh-00[0-5].uc8$' input/experiments/ftftlc-pi5/evidence/hashes | shasum -a256 -c -)
(cd .work/dev && sh build.sh --rpi5)
cc=.work/dev/build/ftftlc-rpi5
sh compile.sh "$cc" base
FTLC_VERIFY_IR=1 sh compile.sh "$cc" candidate -flane-masks
