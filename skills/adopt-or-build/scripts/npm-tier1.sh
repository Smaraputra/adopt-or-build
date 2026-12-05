#!/usr/bin/env bash
# Fill the Tier 1 decision-record rows for npm packages in one call.
# Usage: bash npm-tier1.sh <pkg>[@version] [<pkg>[@version] ...]
# Needs: curl, jq, gh (authenticated). Read-only: nothing is installed.
set -uo pipefail

for spec in "$@"; do
  # Split name and version, keeping the leading @ of scoped names.
  if [[ "$spec" == @*/*@* || ( "$spec" != @* && "$spec" == *@* ) ]]; then
    name="${spec%@*}"; ver="${spec##*@}"
  else
    name="$spec"; ver=""
  fi
  enc=$(jq -rn --arg p "$name" '$p|@uri')

  meta=$(curl -s "https://registry.npmjs.org/$enc")
  if [[ -z "$meta" ]] || echo "$meta" | jq -e '.error' >/dev/null 2>&1; then
    echo "== $spec"
    echo "NOT FOUND on the npm registry. Stop: do not install a name that does not exist."
    echo
    continue
  fi
  [[ -z "$ver" ]] && ver=$(echo "$meta" | jq -r '."dist-tags".latest')

  echo "== $name@$ver"
  echo "$meta" | jq -r --arg v "$ver" '
    (.versions[$v] // {}) as $m |
    "exists:        \(if .versions[$v] then "yes" else "NO (version not published)" end)",
    "published:     \(.time[$v] // "?" | .[0:10])  (package created \(.time.created[0:10]))",
    "license:       manifest=\($m.license // "NONE")",
    "deprecated:    \($m.deprecated // "no")",
    "maintainers:   \([.maintainers[]?.name] | length) (\([.maintainers[]?.name] | join(", ")))",
    "repository:    \(.repository.url // "NONE")",
    "install hooks: \(($m.scripts // {}) | {preinstall, install, postinstall} | with_entries(select(.value != null)) | if length == 0 then "none" else tostring end)"'

  printf "downloads/wk:  "
  curl -s "https://api.npmjs.org/downloads/point/last-week/$name" | jq -r '.downloads // "?"'

  printf "osv (version): "
  curl -s -d "{\"package\":{\"name\":\"$name\",\"ecosystem\":\"npm\"},\"version\":\"$ver\"}" \
    https://api.osv.dev/v1/query | jq -c '[.vulns[]? | .id] | if length == 0 then "none" else . end'

  printf "gh malware:    "
  gh api "advisories?affects=$name&ecosystem=npm&type=malware" --jq 'length' 2>/dev/null || echo "?"

  printf "provenance:    "
  curl -s "https://api.deps.dev/v3/systems/npm/packages/$enc/versions/$ver" \
    | jq -r '(.slsaProvenances // []) | if length > 0 then "yes" else "none" end'

  repo=$(echo "$meta" | jq -r '.repository.url // ""' | sed -E 's#^git\+##; s#^git://#https://#; s#^ssh://git@#https://#; s#\.git$##' \
    | grep -oE 'github\.com[/:][^/]+/[^/#]+' | sed -E 's#github\.com[/:]##')
  if [[ -n "$repo" ]]; then
    gh api "repos/$repo" --jq '"repo:          \(.full_name) license=\(.license.spdx_id // "NONE") archived=\(.archived) pushed=\(.pushed_at[0:10])"' 2>/dev/null \
      || echo "repo:          $repo (not reachable)"
    printf "human commits: "
    gh api "repos/$repo/commits?per_page=100" --jq '[.[] | select(.author.type != "Bot")] | length' 2>/dev/null || echo "?"
    # Print matching README lines, not just keywords: "deprecated" often refers to one prop, not the project.
    warns=$(gh api "repos/$repo/readme" --jq .content 2>/dev/null | base64 -d 2>/dev/null \
      | grep -iE "no longer maintained|maintenance mode|deprecated|not for production|non-production|at your own risk" \
      | sed -E 's/^[[:space:]]+//' | cut -c1-140 | head -3)
    if [[ -z "$warns" ]]; then
      echo "readme warns:  none"
    else
      echo "readme warns:  read these lines in context:"
      echo "$warns" | sed 's/^/                 /'
    fi
  else
    echo "repo:          no GitHub repository linked. Verify the source by hand."
  fi
  echo "next:          confirm the repo's own package.json names $name (copycats link to real repos)"
  echo
done
