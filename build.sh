#!/bin/bash
# Fetches QEMU's own release, checks it, puts our patches on it and builds the arm64 emulator:
#   ./build.sh            build/qemu-system-aarch64
#   ./build.sh --source   only the patched source, in src/
#   ./build.sh --own      without the patches that come from vphone-linux (0004 and 0005): slower
# QEMU_TARBALL=FILE: the release, if you have it. JOBS=N: compilers at once (default: one for each processor).
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
VERSION=11.2.0
SHA256=baae6eac4a6dbeffaff194e23f0fe7f72514480071bb2d0f0e9b70c3b4aaded5
PACKAGE=quincekit-3

source_only=no own=no
for option in "$@"; do
	case $option in
	--source) source_only=yes ;;
	--own) own=yes ;;
	*) sed -n '2,6s/^# \{0,1\}//p' "$0"; exit 2 ;;
	esac
done
patches=(patches/*.patch)
[ $own = no ] || patches=(patches/000[123]-*.patch)

missing=()
for tool in curl tar xz patch sha256sum python3 ninja pkg-config cc; do
	command -v $tool > /dev/null || missing+=("$tool")
done
[ ${#missing[@]} = 0 ] || { echo "build.sh: not found: ${missing[*]} (README.md, \"Build\")"; exit 1; }
for library in glib-2.0 pixman-1 sdl2 slirp; do
	[ $source_only = yes ] || pkg-config --exists $library ||
		{ echo "build.sh: no development files of $library (README.md, \"Build\")"; exit 1; }
done

# the source again only when the patches are others: a second build then compiles just what changed
key=$(cat "${patches[@]}" | sha256sum | cut -d' ' -f1)
if [ "$(cat src/.patched 2> /dev/null)" != "$key" ]; then
	tarball=${QEMU_TARBALL:-qemu-$VERSION.tar.xz}
	[ -f "$tarball" ] || { curl -fL -o "$tarball.part" "https://download.qemu.org/qemu-$VERSION.tar.xz"
		mv "$tarball.part" "$tarball"; }
	echo "$SHA256  $tarball" | sha256sum -c --quiet || { echo "build.sh: $tarball is not QEMU's release"; exit 1; }
	if [ -e src ]; then
		[ -f src/.patched ] || { echo "build.sh: src/ is not from this script: move it away first"; exit 1; }
		rm -rf src
	fi
	rm -rf src.new
	mkdir src.new
	tar xf "$tarball" -C src.new --strip-components=1
	for patch in "${patches[@]}"; do
		echo "$patch"
		patch -s -p1 -d src.new < "$patch"
	done
	# (a file without its patch again has the release's old date, and would not be compiled again)
	sed -n 's/^+++ b\///p' patches/*.patch | sort -u | (cd src.new && xargs touch -c)
	echo "$key" > src.new/.patched
	mv src.new src
fi
[ $source_only = no ] || exit 0

mkdir -p build
cd build
[ -f build.ninja ] || ../src/configure --target-list=aarch64-softmmu --with-pkgversion=$PACKAGE --enable-sdl \
	--enable-slirp --disable-docs --disable-user --disable-guest-agent --disable-tools --disable-werror
ninja ${JOBS:+-j "$JOBS"} qemu-system-aarch64
./qemu-system-aarch64 --version | head -1
echo "$PWD/qemu-system-aarch64"
