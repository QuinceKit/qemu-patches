# QEMU patches for QuinceKit

Patches that make [QEMU](https://www.qemu.org) 11.2.0 a better emulator for a virtual iOS device, and a script that
builds it. QuinceKit's device manager uses it when it is cloned beside `dev-kit`. This is not QEMU itself, and
neither the QEMU project nor Apple has anything to do with it.

| Patch | What it does | From |
| --- | --- | --- |
| 0001 | The processor's counter runs at exactly the frequency asked for. iOS expects 24 MHz; without this, sound has gaps | us |
| 0002 | Clicks land where you point in an SDL window of another size than the guest's screen | us |
| 0003 | `QUINCE_WINDOW=TITLE`: a window of the phone's proportions that never captures the mouse; Ctrl + drag pinches | us |
| 0004 | Larger TLBs, and TLB flushes that need not stop every emulated processor (`QEMU_TLB_UNSYNCED=2`) | [vphone-linux](https://github.com/YahiaAngelo/vphone-linux) |
| 0005 | Translated code is kept when iOS switches between programs, and jumps skip the lookup (`QUINCE_JUMPS=0`: off) | after vphone-linux |

0002 is a mistake in QEMU 11.2.0 itself and shows with any guest that has an absolute pointer.

## Build

On Linux, with about 1 GB of free disk space. The script downloads QEMU's release (184 MB), checks it against a known
SHA-256 sum, applies the patches and compiles.

```sh
# Arch:           sudo pacman -S --needed base-devel ninja python glib2 pixman sdl2-compat libslirp zstd
# Debian, Ubuntu: sudo apt install build-essential ninja-build python3-venv pkg-config curl xz-utils \
#                     libglib2.0-dev libpixman-1-dev libsdl2-dev libslirp-dev libzstd-dev
git clone https://github.com/QuinceKit/qemu-patches.git
cd qemu-patches
./build.sh
```

The emulator is then `build/qemu-system-aarch64`. Nothing is installed. The package names for Debian and Ubuntu are not
tested. `./build.sh --own` leaves out 0004 and 0005.

## Use

```sh
QUINCE_WINDOW="My device" build/qemu-system-aarch64 -M virt -cpu cortex-a76,cntfrq=24000000 -display sdl ...
```

The second finger of a pinch reaches the guest as the pointer's "side" button. The guest's driver has to turn it into a
touch, as the one in [hakios-xnu-kernel](https://github.com/QuinceKit/hakios-xnu-kernel) does.

## What has been tested

iOS 26.6.2 on our kernel, emulated on a 12-thread x86-64 laptop with Arch Linux: it boots, plays sound, takes clicks and
pinches, and can be saved and resumed. Other guests, other hosts and hardware acceleration (KVM) are not tested.

## Change a patch

`./build.sh --source` makes `src/`. Change it there, and put the difference into the patch it belongs to. The script makes
`src/` anew whenever a patch has changed, so keep your work elsewhere first.

## License

Each patch has the license of the code it changes; 0004 and 0005 carry vphone-linux's terms, GPLv3 and AGPLv3. See
[LICENSE.md](LICENSE.md), also for why there are no ready-made programs here.
