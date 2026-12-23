# HOME BASE — where we come back to if the bench fails

Pinned 2026-12-23, before any KAIRO stage work. Barticus: "if we fail we fall back to here! & start
again on another trajectory". This is that place, written down so it is a commit and not a memory.

    kidulgames   f0105dfa8429   kcontrols: the tattoo walk, wired and shipped off
    KidulWM      72054938c671   lab: the tattoo walk measured in the app
    aig          405407b105f4   lab: KAIRO — the Cairo factor, and its sibling axis Kwayland

State of the house at this pin:

- the cabinet draws with the per-ball painter again (`tattoo_walk = false`); all 18 proof frames are
  byte-identical to the pre-tattoo baseline, so `run.sh` is green.
- the tattoo walk itself is in the tree, off, with the three bugs it cost us commented at their sites.
- system cairo and libwayland are untouched on every machine. Nothing in KAIRO removes them.

## How to fall back

    git -C ~/dev/kidulgames  checkout f0105dfa8429
    git -C ~/dev/KidulWM      checkout 72054938c671
    git -C ~/dev/aig          checkout 405407b105f4

Then rebuild each. No drive image, no restore, no data migration: the lab work lives only in
`aig/lab/`, and `aig/lab` is the one tree that is allowed to be a dead end.

## The rule this pin encodes

The lab never modifies the house. A failed experiment costs a week in `aig/lab`, never a broken KSD.
If a future stage cannot say that sentence about itself, it is not a lab stage — it is a house change,
and it needs a law and Barticus in the room.
