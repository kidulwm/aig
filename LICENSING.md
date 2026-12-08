# aig licensing

aig is the Kidul Zig toolchain: Zig, with Z swapped for A.

  LICENSE        upstream Zig. The MIT License (Expat), Copyright (c) Zig contributors.
                 Untouched. MIT code cannot be re-licensed, and we do not try.

  COPYING        aig's own layer. GNU GPLv3.
                 Covers: the a/ namespace (a/a.zig, a/fs.zig, a/img.zig), the aig
                 changes to build.zig, patches/, and the aig-only docs.

  per-file       Each aig-owned .zig file carries
                 `// SPDX-License-Identifier: GPL-3.0-or-later`.

## Why the split

Upstream stays MIT because that is the licence it arrived under. Everything we add on
top is GPLv3: stronger than MIT, FSF-approved and OSI-approved, and non-revocable —
once it is out, it stays out.

GPLv3 over MIT is a one-way compatible combination. The built toolchain as shipped is
therefore GPLv3, while the upstream tree inside it remains MIT for anyone who wants to
take that part back out.

## The network carve-out

Kidul's network-facing organs — knetd, kbrain — carry AGPLv3 instead, in their own
repositories. AGPL closes the loophole GPLv3 leaves open: if you offer the program to
others over a network, you owe them the source. That is the right licence for a
service endpoint and the wrong one for a compiler.

aig is a local toolchain. No network service, no AGPL. GPLv3 is the correct ceiling
here, and the network components that talk to the KWEB carry their own licence.

## For Codeberg

Both licences are on Codeberg's approved list: OSI-approved and FSF-approved free
software licences. Public hosting of this repository is compatible with their terms.
