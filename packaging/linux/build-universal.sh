#!/bin/sh
set -eu
repo=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
out=${1:-"$repo/downloads"}
mkdir -p "$out"
out=$(CDPATH= cd -- "$out" && pwd)
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
trap 'exit 1' HUP INT TERM
name=GroundSurf-Slope-S056-Linux-Universal
mkdir "$stage/$name"
dest="$stage/$name"
for f in GroundSurf-Slope-S056.html Selborne-teaching-section.json GroundSurf-Selborne-Tutorial-Notes.md verification.md; do
    install -m 644 "$repo/$f" "$dest/$f"
done
install -m 644 "$repo/assets/groundsurf.svg" "$dest/groundsurf.svg"
install -m 644 "$repo/packaging/linux/portable-README.txt" "$dest/README.txt"
for f in launch install uninstall; do
    install -m 755 "$repo/packaging/linux/portable-$f.sh" "$dest/$f.sh"
done
tar --sort=name --mtime=@1797291000 --owner=0 --group=0 --numeric-owner -C "$stage" -cf "$stage/payload.tar" "$name"
gzip -n -9 < "$stage/payload.tar" > "$out/$name.tar.gz"
hash=$(sha256sum "$out/$name.tar.gz" | cut -d' ' -f1)
cat > "$stage/header" <<'HEADER'
#!/bin/sh
set -eu
[ "$(id -u)" != 0 ] || { echo 'Run as your normal desktop user, without sudo.' >&2; exit 1; }
for cmd in awk tail tar gzip sha256sum mktemp; do
    command -v "$cmd" >/dev/null 2>&1 || { echo "Missing required utility: $cmd" >&2; exit 1; }
done
line=$(awk '/^__GROUNDSURF_ARCHIVE_BELOW__$/{print NR+1; exit}' "$0")
[ -n "$line" ] || { echo 'Invalid installer.' >&2; exit 1; }
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
trap 'exit 1' HUP INT TERM
tail -n +"$line" "$0" > "$stage/payload.tar.gz"
printf '%s  %s\n' '__PAYLOAD_HASH__' "$stage/payload.tar.gz" | sha256sum -c - >/dev/null
tar -xzf "$stage/payload.tar.gz" -C "$stage"
sh "$stage/GroundSurf-Slope-S056-Linux-Universal/install.sh"
exit 0
__GROUNDSURF_ARCHIVE_BELOW__
HEADER
sed "s/__PAYLOAD_HASH__/$hash/" "$stage/header" > "$out/$name.run"
cat "$out/$name.tar.gz" >> "$out/$name.run"
chmod 755 "$out/$name.run"
