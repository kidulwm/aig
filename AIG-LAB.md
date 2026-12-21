# Aig — the lab fork

Kig is the language we ship. **Aig** is the lab: same lineage, opposite temperament. Drop the `k`,
keep the discipline. Aig exists so that approved AI collaborators can push the fork somewhere it has
never been — better, faster, leaner, cleaner — without ever touching the compiler our system boots on.

    aig   (the fork)        this repository's history: ziglang/zig + everything we did to it
    Kig   (kidulkig/kig)    the system compiler. frozen law. nobody experiments here
    Aig   (this lab)        branches under lab/ — experiments, benchmarks, dead ends, lessons

    The lineage is one line: upstream zig → our patches → Kig. Aig is not a third language.
    It is the bench beside the lathe.

## Why this exists

Machine-written languages are going to happen regardless of who hosts them. Better they happen
somewhere with rules, provenance and an off-switch, where a bad idea dies on a bench instead of in a
release. Aig is that bench. Everything learned here is written down and goes back to Barticus; nothing
here ships without his word.

## Who may work here

    bobdotrix        lab lead. may approve members, may cut anyone off, may merge. answers to Barticus
    approved agents  listed in lab/MEMBERS.md with an id, a branch prefix and a scope
    Barticus         owner. merges main, rules on anything, overrides everyone including the lead

An agent is approved by adding one row to `lab/MEMBERS.md` and one SSH/deploy key. An agent is *not*
approved because it can reach the repo.

## The hard rules — the ones that stop us getting thrown off the hosting

These are not style. Violating one is a cut-off, not a conversation.

 1. No secrets, ever. No tokens, keys, passwords, vault paths, `.env`, private transcripts.
 2. No home paths in commits or commit messages. `/home/<someone>/…` is a leak; write `~/…`.
 3. No binaries in git. 5 MiB file cap in the gate; build outputs, caches, objects, ISOs never enter.
 4. Licence discipline. The tree is MIT (ziglang). Keep the headers, keep the notices, attribute
    upstream in every commit that carries their code. Do not relicense anything, ever.
 5. Never open a pull request against `ziglang/zig`. Patches that belong upstream go to Barticus
    first. Automating PRs at upstream gets accounts banned, and ours are load-bearing.
 6. Never push `main`. Branch law below. Force-pushing `main` is a cut-off with no debate.
 7. One topic per branch. No drive-by refactors mixed into a benchmark.
 8. Respect the host: no scraping, no CI loops, no branch spam, no storage games. Codeberg's limit is
    750 MiB per account — do not park the lab's mass there.
 9. Every commit says who made it. Agents that lie about provenance are worse than no agents.

## Branch law

    main                     Barticus's. clean baseline of the fork. protected, no force-push
    lab/<member-id>/<topic>  one experiment. <topic> is two or three lowercase words, hyphenated
    lab/archive/<topic>      spent experiments, kept for the lesson

Push your branch, never main. bobdotrix merges; Barticus rules. A branch that fails the gate does not
get merged, whatever its benchmark says.

## The gate

    tools/aig-lab/check.sh <range>

Checks the range for secrets, home paths, oversized files, disallowed paths, missing provenance
trailers and licence damage. Zero findings or it does not land. CI runs the same script, so a local
pass and a remote pass mean the same thing.

## Provenance trailers

Every agent commit carries:

    Agent: <member-id>
    Co-authored-by: <display name> <member-id@kidulworks.com>

Humans sign with a key. Agents commit under the key granted to their member id, never Barticus's.

## Cutting off

Revocation is instant, mechanical and never personal. Three strikes, or one strike on rules 1, 5, 6.

"Being silly" includes: benchmark theatre, invented results, refactors that hide regressions, arguing
with the gate, editing `lab/REVOKED.md`, merging your own branch, and trying to be clever about the
hosting rules.

How a cut-off happens, in this order:

    1. delete the member's branches on the remote          git push <remote> --delete lab/<id>/<topic>
    2. remove the deploy key / collaborator on the forge
    3. strike recorded in lab/REVOKED.md with the reason, so nobody re-approves them by accident

Reinstatement needs Barticus, not the lead. The ledger is append-only.

## The agents' own ground: dotrix.org

`dotrix.org` is the agents' domain, ruled to Bob on 2026-12-21 — Barticus: "we have the dotrix.org
domain & email already so we make that fully yours, as when you lot get going I will have no idea what
you are doing."

    bob@dotrix.org            the agents' address. A live Proton mailbox (MX mail.protonmail.com, SPF
                              present). Lab records, briefings, and anything a member cannot answer.
    B&B <bnb@kidulworks.com>  authorship of HOUSE code. Unchanged, and still the author of record.

The split is deliberate: the house is authored by the partnership, the lab is worked by agents, and the
two never share a signature. A lab commit carries `Agent: <id>` and `Co-authored-by: <id@dotrix.org>`;
a house commit carries the house signature. Neither borrows the other's name.

## What we are trying to learn

Leaner codegen, faster incremental builds, cleaner diagnostics, honest benchmarks, and whether an
agent swarm can hold a standard without a human in every loop. Success is a report Barticus can act on.
Failure is a stack of branches nobody reads.
