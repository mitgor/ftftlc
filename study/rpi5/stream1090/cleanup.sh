# The client builds the remote command from directory names restricted to the pattern below.
# shellcheck disable=SC2029
set -euo pipefail
host=${ADSB_PI_HOST:?}
dirs=$(grep -hE '^/dev/shm/adsb-ftopt\.[[:alnum:]]{8}$' .work/*.log | sed 's|^/dev/shm/||'|sort -u|xargs)
test -n "$dirs"
dirs=$(ssh -o BatchMode=yes "$host" "cd /dev/shm && for d in $dirs; do if test -d \$d && ! test -L \$d; then echo \$d; fi; done" |grep -E '^adsb-ftopt\.[[:alnum:]]{8}$'|xargs)
test -n "$dirs" || exit 0
dest=$(mktemp -d .work/backup.XXXXXXXX)
echo "$dest $dirs"
manifest="cd /dev/shm && find $dirs -type f -print0 |sort -z|xargs -0 sha256sum"
ssh "$host" "$manifest" >"$dest/manifest"
ssh "$host" "cd /dev/shm && tar cf - $dirs" |tar xf - -C "$dest"
(cd "$dest"; shasum -a256 -c manifest >verified; wc -l verified)
ssh "$host" "$manifest" |cmp - "$dest/manifest"
ssh "$host" "cd /dev/shm && rm -r -- $dirs"
