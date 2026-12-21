#!/usr/bin/env bash
# Cut a lab member off. Dry-run unless --yes. Deletes their branches, records the strike, and prints
# the forge steps that a script cannot take for you (key removal is deliberately manual).
#   usage: tools/aig-lab/cutoff.sh --yes <member-id> <strike:1|2|3> <rule:1-9> "<what happened>" [remote]
set -u
yes=0; [ "${1:-}" = "--yes" ] && { yes=1; shift; }
if [ $# -lt 4 ]; then
  echo "usage: $0 [--yes] <member-id> <strike 1|2|3> <rule 1-9> \"<what happened>\" [remote]" >&2
  exit 2
fi
member=$1; strike=$2; rule=$3; what=$4; remote=${5:-aiglab}
cd "$(git rev-parse --show-toplevel)" || exit 1

branches=$(git ls-remote --heads "$remote" "refs/heads/lab/$member/*" | sed 's#.*refs/heads/##')

echo "member : $member"
echo "strike : $strike/3   rule: $rule"
echo "reason : $what"
echo "remote : $remote"
if [ -z "$branches" ]; then
  echo "branches: none on $remote"
else
  echo "branches to delete:"; echo "$branches" | sed 's/^/  - /'
fi

if [ "$yes" -ne 1 ]; then
  echo; echo "dry run — nothing changed. re-run with --yes."
  exit 0
fi

if [ -n "$branches" ]; then
  while read -r b; do
    [ -n "$b" ] || continue
    git push "$remote" --delete "$b" && echo "deleted $b"
  done <<< "$branches"
fi

printf '%s · %s · %s/3 · rule %s · %s · branches deleted on %s\n' \
  "$(date +%F)" "$member" "$strike" "$rule" "$what" "$remote" >> lab/REVOKED.md
git add lab/REVOKED.md
git commit -q -m "lab: cut off $member (strike $strike/3, rule $rule)

$what

Branches deleted on $remote. Key removal is manual on the forge: no script holds that power."
echo "recorded in lab/REVOKED.md"

cat <<EOF

still manual, on purpose:
  github : gh api -X DELETE repos/<owner>/<repo>/collaborators/<member>     (or Deploy keys page)
  codeberg: Settings -> Deploy keys / Collaborators -> remove the member's key
reinstatement needs Barticus, not the lead.
EOF
