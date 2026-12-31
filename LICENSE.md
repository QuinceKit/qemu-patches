# License

QEMU as a whole is under the GNU General Public License, version 2; many of its files allow later versions, and some have
other licenses that fit it. Each file says which. QEMU is a trademark of Fabrice Bellard.

- **`build.sh` and the documents:** GNU General Public License, version 3 or later.
- **Patches 0001, 0002 and 0003** are ours. Each change has the license of the file it changes: GPL-2.0-or-later,
  LGPL-2.1-or-later or MIT.
- **Patches 0004 and 0005** come from the QEMU of vphone-linux, <https://github.com/YahiaAngelo/qemu-vphone>, by
  YahiaAngelo and, for one change, omgelf; each patch names the commits. That project is a fork of ChefKiss Inferno,
  <https://github.com/ChefKissInc/QEMUAppleSilicon>. Its license is version 3 of the GPL, with its authors' own parts under
  version 3 of the GNU Affero General Public License. Treat these two patches as under those terms.

**No ready-made programs.** Some of QEMU's files allow only version 2 of the GPL, which does not go together with version 3
in a program that is given to others. You may build and use one yourself. If you want to give a build to others, use
`./build.sh --own`, and check QEMU's terms first.

The texts: [GPL 2](COPYING.GPL-2.0), [LGPL 2.1](COPYING.LGPL-2.1), [GPL 3](COPYING.GPL-3.0),
[AGPL 3](COPYING.AGPL-3.0).
