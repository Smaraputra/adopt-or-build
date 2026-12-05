# Vetting: how to fill each scorecard row

Commands checked on 2026-10-01. Variables: `R=owner/repo`, `P=package`, `V=version`. Record the command and its result as the row's evidence.

For npm, `bash scripts/npm-tier1.sh <pkg>[@version] ...` (relative to the skill folder) runs the Tier 1 subset of the commands below in one call. Use the individual commands for other ecosystems, for Tier 2 depth, and to follow up anything the script flags.

## License

Read the license at three levels, because they disagree more often than expected.

```bash
# Repo level. Also compare full_name with what you asked for: renamed repos redirect silently.
gh api repos/$R --jq '{full_name, archived, license: .license.spdx_id}'

# Every license-like file in the tree (truncates on very large repos; use a shallow clone there)
gh api "repos/$R/git/trees/HEAD?recursive=1" \
  --jq '[.tree[].path | select(test("(^|/)(LICEN[CS]E|COPYING|NOTICE)[^/]*$"; "i"))]'

# Manifest level
npm view $P license
curl -s https://packagist.org/packages/$P.json | jq '.package.versions | to_entries[0].value.license'
```

Then read, by hand:

- The README's licensing section and any `LICENSING.md`. A folder can be relicensed only in prose plus its own manifest, with no license file: coss declares `apps/ui` MIT that way while the repo root is AGPL-3.0.
- The full license text whenever the SPDX id is `NOASSERTION` or `null`. GitHub returns NOASSERTION for custom, multi-license, and open-core files. React Bits (MIT plus Commons Clause), n8n (Sustainable Use License), Medusa, and many open-core repos report it.
- Open-core markers: `ee/` folders, `*.ee.*` files, `@license Enterprise` headers, proprietary "Enterprise Materials" carve-outs inside otherwise permissive repos.
- The license of every add-on, plugin, and module you will ship, not only the base. Odoo is LGPL-3.0, while OCA `server-brand` modules mix AGPL-3 and LGPL-3 (`grep '"license"' <module>/__manifest__.py`).

Transitive dependencies:

```bash
pnpm licenses list --json            # pnpm
composer licenses --format=json      # Composer
npx license-checker-rseidelsohn       # npm projects (the original license-checker is unmaintained)
pip-licenses                          # Python
```

Interpretation rules:

| Situation | Meaning |
|---|---|
| No license file | All rights reserved. GitHub's terms allow viewing and forking on GitHub, not reuse. |
| npm `"UNLICENSED"` | Proprietary. Not the same as the SPDX `Unlicense`. |
| `"SEE LICENSE IN <file>"` | Custom terms. Read the file. |
| Permissive (MIT, BSD, Apache-2.0) | Keep notices. Apache-2.0 also requires carrying NOTICE and marking modified files. |
| Weak copyleft (LGPL, MPL) | Obligations attach at library or file level. Modified files stay under the license. |
| GPL | Delivering modified code to a client is conveying it: the client gets the source and GPL rights. |
| AGPL | Also triggers when users reach a modified version over a network. Hosting our modified copy means offering its source. |
| Source-available (BUSL, FSL, Elastic, SSPL, Commons Clause, Sustainable Use, PolyForm) | Not open source. Usually bars competing or hosted-for-others use. A human decides. |
| Mandatory attribution clauses | Can block white-labelling. OSPOS requires its footer visible and unmodified on every page. |
| Paid template licenses | ThemeForest standard licenses cover one end product for one client. Check reuse terms before a second client. |

`spdx.org/licenses/licenses.json` gives `isOsiApproved` per id. choosealicense.com and tldrlegal.com summarize terms.

## Maintenance

```bash
gh api repos/$R --jq '{archived, pushed_at, open_issues: .open_issues_count}'
gh release list -R $R -L 5
# Human commits among the last 100 (bot commits make dead repos look alive)
gh api "repos/$R/commits?per_page=100" --jq '[.[] | select(.author.type != "Bot")] | length'
# README warnings
gh api repos/$R/readme --jq .content | base64 -d \
  | grep -iE "no longer maintained|maintenance mode|deprecated|not for production|non-production|at your own risk"
npm view $P deprecated
curl -s https://packagist.org/packages/$P.json | jq '.package.abandoned'
```

Signals: a release within 12 months and human commits within 90 days, a README that does not disclaim production use, issues that get responses. A commit stream of only CI or dependency bumps is not maintenance.

## Maintainers and bus factor

```bash
gh api "repos/$R/contributors?per_page=10" --jq '.[] | "\(.login) \(.contributions)"'
npm view $P maintainers
```

One person holding most commits, or a single npm maintainer, is a risk to record, not an automatic rejection. Weigh it against how hard the package would be to replace.

## Governance and relicensing risk

Upstreams change terms. Recent verified cases: Redis moved to source-available terms in 2024 and added AGPL in 2025, Elastic added AGPL in 2024, MinIO entered maintenance mode in late 2025 and was archived in 2026, and Cal.com closed its source on 2026-04-14, leaving an MIT "Cal.diy" community edition with enterprise features removed and a non-production warning. A single company holding all copyright (often via a CLA) can relicense future versions. Record whether the project is foundation-governed, multi-vendor, or single-company.

## Security and supply chain

```bash
# Advisories for the exact version
curl -s -d "{\"package\":{\"name\":\"$P\",\"ecosystem\":\"npm\"},\"version\":\"$V\"}" \
  https://api.osv.dev/v1/query | jq '[.vulns[]? | .id]'
gh api "advisories?affects=$P&ecosystem=npm" --jq '[.[] | {ghsa_id, severity, type}]'
gh api "advisories?affects=$P&ecosystem=npm&type=malware" --jq 'length'

# deps.dev: licenses, advisory keys, provenance (URL-encode scoped names)
curl -s "https://api.deps.dev/v3/systems/npm/packages/$(jq -rn --arg p "$P" '$p|@uri')/versions/$V" \
  | jq '{licenses, advisoryKeys, provenance: (.slsaProvenances | length)}'

# OpenSSF Scorecard. A 404 or empty result means the repo is not in the scanned set: record "no data", not a pass.
curl -s https://api.securityscorecards.dev/projects/github.com/$R \
  | jq '{score, checks: [.checks[] | {name, score}]}'

# Install-time scripts. Only these three run when installed as a dependency; prepare does not.
npm view $P scripts --json | jq '{preinstall, install, postinstall}'

# Whole project, after a trial install
pnpm audit          # or npm audit, composer audit, pip-audit
osv-scanner scan -r .    # if installed; reads pnpm-lock.yaml, composer.lock, uv.lock, requirements.txt
```

For a whole app, also search its CVE history and note how fast past issues were fixed. `gh api repos/$R/security-advisories` only lists advisories published through GitHub, and many vendors publish elsewhere (Odoo returns 0 there), so also check osv.dev, the NVD, and the vendor's own security page. An empty result from one source is not proof of none.

Gate on specific Scorecard checks (Dangerous-Workflow, Code-Review, Branch-Protection, Token-Permissions, Maintained), not the aggregate score.

Version-dependent protections. Check what the local tools give you:

| Protection | Available from |
|---|---|
| Dependency build scripts blocked by default, `pnpm approve-builds` | pnpm 10.1 |
| Release-age gate (`minimumReleaseAge`) on by default, `pnpm sbom` | pnpm 11 |
| Dependency install scripts off by default | npm 12 |
| `composer audit --abandoned` flag | Composer 2.8 |
| Updates to versions with advisories blocked by default (`audit.block-insecure`) | Composer 2.9 |

Older versions still run dependency install scripts. On them, read the scripts first or install with `--ignore-scripts` during trials. Socket Firewall Free (`npx sfw pnpm install`) blocks confirmed malware on npm and PyPI without an account.

Why this matters: npm worm and hijack incidents hit widely used packages repeatedly in 2025 and 2026 (the Shai-Hulud worm, a compromised axios release that shipped a remote access trojan through a postinstall script, and later preinstall worms). Each stole tokens from the installing environment, which is why trials run without credentials.

## Canonical package

```bash
curl -s https://registry.npmjs.org/$P \
  | jq '{name, created: .time.created, modified: .time.modified, repo: .repository.url, maintainers: [.maintainers[].name]}'
curl -s https://api.npmjs.org/downloads/point/last-week/$P | jq .downloads
```

Then open the linked repo's own manifest and confirm it publishes the same name. See the name-verification steps in `discovery.md`.

## Fit

```bash
npm view $P type exports types peerDependencies engines dependencies dist.unpackedSize
npx --yes @arethetypeswrong/cli --pack .   # in a trial dir; or --from-npm $P
npx --yes publint
```

- Peer ranges cover the project's React, Next.js, Tailwind, PHP, or WordPress versions.
- shadcn projects: grep the source for `@radix-ui/` or `radix-ui` versus `@base-ui/react`. A Radix item does not belong in a Base UI project (see `react-site-stack`).
- Runtime network calls: grep built output for CDN URLs and fetches. Some packages download WASM or fonts from a CDN at runtime, which breaks under a strict CSP and adds a third-party dependency.
- Data model, locale and currency, timezone handling, test presence, and docs that match the current version.
- Bundle size: bundlephobia.com or pkg-size.dev.

## Code spot-check (Tier 2)

Read before adopting: entry points, data layer and migrations, auth and sessions, payment and webhook signature handling, env handling, install and build scripts, `.github/workflows` (look for `pull_request_target` and unpinned actions). Scan for secrets with `gitleaks detect` and for phone-home or obfuscation with:

```bash
grep -rnE "eval\(|new Function|child_process|atob\(" --include=*.{js,ts,mjs,cjs,php,py} .
```

## SaaS candidates

Check the status page history, plan limits, data processing terms and region, deprecation policy, country and currency coverage, and the data export path. Run the package checks above on its official SDK, or plan a typed client per `adoption.md`.

## Trap catalogue

Real cases, all verified. Each line is a pattern to look for, not a verdict on the project today.

| Pattern | Example |
|---|---|
| Folder-level license split | coss: AGPL-3.0 root, MIT `apps/ui` |
| Permissive repo flagged not for production | Cal.diy |
| Upstream closes source or relicenses | Cal.com, Redis, Elastic |
| Archived after maintenance mode | MinIO |
| Proprietary carve-out inside a permissive repo | Medusa (`ENTERPRISE-LICENSE.md`, repo now reports NOASSERTION) |
| Needed feature only in the enterprise or paid edition | Odoo kitchen display (Enterprise only, absent from Community) |
| Per-project premium license | Schedule-X premium |
| Mandatory visible attribution | OSPOS footer |
| Permissive plus Commons Clause | React Bits (free) |
| No license at all | `@calcom/atoms`, Store-POS |
| Official SDK stale or unlicensed | Midtrans Node and PHP clients, xendit-node |
| README declares maintenance mode | html5-qrcode, @zxing/library |
| Radix component offered to a Base UI project | `@calcom/atoms` |
| Source-available license barring hosting for others | n8n |
| Add-on licensed differently from the base | Odoo (LGPL) with OCA modules (AGPL-3 and LGPL-3) |

## Soft scores

After the stop-and-ask list is clear, compare finalists on these. Weights are house weights, not a standard. Score each 0, 1, or 2 and multiply.

| Criterion | Weight |
|---|---|
| Human commit within 90 days and a release within 12 months | 3 |
| Two or more active maintainers, ideally from more than one organization | 2 |
| Issue response and PR closure | 2 |
| Scorecard checks listed above | 2 |
| Fit: docs, tests, locale, data model | 2 |
| Provenance present | 1 |
| Dependency weight | 1 |
| Types and packaging clean (`attw`, `publint`) | 1 |
| Adoption relative to alternatives | 1 |
| Foundation or multi-vendor governance | 1 |

Background: the OpenSSF Concise Guide for Evaluating Open Source Software (best.openssf.org) asks the same questions as an unweighted checklist.
