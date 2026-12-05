---
name: adopt-or-build
description: "Use when choosing, recommending, or adopting a template, starter, boilerplate, package, library, plugin, add-on module, self-hostable or forkable app, or SaaS API; when asked whether a template or library exists for something (a booking system, POS, CMS, dashboard, scanner); or before running pnpm add, npm install, composer require, uv add, pip install, git clone, or a fork of anything not already in the project."
license: MIT
compatibility: "The npm tier-1 script needs bash, curl, jq and network access to the npm registry."
metadata:
  author: "Smaraputra"
  version: "1.0.0"
---

# Adopt or Build

## Overview

Adopting code is a decision about license, security, maintenance, and exit cost, not only about features. Agents check features and the headline license well and reliably skip the rest: security advisories, install scripts, whether the package is the canonical one, the licenses of add-ons they ship alongside the main component, and how many sources they searched before concluding nothing exists. This skill makes those parts structural, through a tiered depth, a discovery recipe, and a decision record with required rows.

Detail lives in three references. Read the one you need at the step that needs it:

- `references/discovery.md`: where to look per category, search order, query techniques, dead sources, package-name verification.
- `references/vetting.md`: the command for every scorecard row, license reading, trap catalogue, soft-score weights.
- `references/adoption.md`: integration modes, editing without losing upgrades, patching, forks, starters, copy-in UI, shipping obligations, SaaS adapters, upkeep.

## Tiers

Pick the tier from what the thing touches, not from how small it looks. When unsure, go one tier up.

For npm packages, `bash scripts/npm-tier1.sh <pkg>[@version] ...` (relative to the skill folder) gathers most Tier 1 evidence in one read-only call: existence, license in manifest and repo, maintainers, install hooks, advisories, malware, provenance, archived flag, human commits, and README warnings. It stops on names that do not exist. Other ecosystems use the commands in `references/vetting.md`.

| Tier | Applies to | Required |
|---|---|---|
| 0 | Already in the project lockfile, or assigned to that job by the `react-site-stack` routing table | Confirm the exact name and version exist on the registry. Nothing else. |
| 1 | A new library that does not itself store or send data server-side, take payments, or implement auth. Personal data merely passing through a client-side library (a scanner, a form widget) stays Tier 1, because the runtime network calls row covers exfiltration. | The Tier 1 rows of the decision record, each with its evidence, in the PR description or the project's decision log |
| 2 | Anything that stores or sends data server-side, takes payments, or implements auth; a whole app, starter, template, fork, or plugin system; code copied into the deliverable (vendored or forked); a SaaS vendor; a paid license | The full process below and a decision record file |

## Demo, prototype, or time-boxed work

When the user says the work is a demo, prototype, spike, or throwaway, or sets an explicit time box, follow their scope instead of the full Tier 2 process:

1. Fill the Tier 1 rows for everything you install. They protect the machine and credentials you install on, so they are not optional.
2. Mark the record `Status: provisional` and list the Tier 2 rows still open.
3. Before the work ships or is handed to a client, complete the open rows. A provisional record is a debt, not a decision.

## Process (Tier 2)

1. **Frame the need.** Write the must-haves. State the delivery mode, because it decides which license clauses fire: we host it, the client hosts it, the client receives the source, or it is SaaS. Note the budget including per-project or per-seat fees, the expected lifetime, and who maintains it afterward.
2. **Discover across source types.** For the category, check at least three source types from `references/discovery.md`, plus any reference the house skills name for that job (for example `react-site-stack` names coss particles as the composition reference for complex UI). Always carry two extra options to the end: build it, and buy it (a SaaS or hosted product).
3. **Shortlist** two to four candidates, plus build and buy.
4. **Vet** the leading candidate and the runner-up by filling every scorecard row with evidence. Commands are in `references/vetting.md`.
5. **Trial** anything you will run: a scratch directory, no credentials in the environment, install scripts blocked, then build it and run its tests.
6. **Record** the decision in the project's existing decision log, or `docs/decisions/YYYY-MM-DD-<topic>.md` if there is none.
7. **Integrate** using the cheapest mode that works, per `references/adoption.md`. A fork also gets an `UPSTREAM.md`.

"Not found" is a claim about the sources you checked, not about the world. Before concluding that no template, block, or package exists, list the sources you checked in the record. One registry or one search engine is one source.

## Decision record

Every row needs a result and the evidence that produced it: the command, API call, or URL. A row without evidence is unfilled. Tier 1 fills the rows marked T1.

```markdown
# <Need>: <chosen option>

Date: YYYY-MM-DD | Tier: 1 or 2 | Status: final or provisional | Delivery mode: we host / client hosts / client receives source / SaaS

## Need
Must-haves, budget, lifetime, maintainer after handover.

## Sources searched
Each source type checked, with the query used.

## Candidates
| Candidate | Path (buy / adopt / engine plus custom / build) | Verdict | Reason |

## Scorecard: <chosen> (and runner-up)
| Row | Result | Evidence |
|---|---|---|
| T1 License of the main component (repo file, README licensing section, manifest field) | | |
| License of every add-on, plugin, module, and notable transitive dependency we ship | | |
| Needed features outside enterprise, commercial, or paid paths | | |
| T1 Maintenance: last release, human commits, archived flag, README warnings | | |
| T1 Maintainers and bus factor | | |
| T1 Security: advisories for the pinned version, and the project's CVE history | | |
| T1 Canonical: registry name exists, repo links back, publisher matches | | |
| T1 Install scripts and runtime network calls (CDN fetches, telemetry) | | |
| Fit: stack, peer ranges, primitive layer (Base UI or Radix), data model, locale | | |
| Exit: data export path, replacement candidate, adapter boundary | | |

## Integration mode and why
## Obligations we accept
Notices to keep, source offers, attribution, trademark renames, fees.
```

## Stop and ask the user

These are not automatic rejections. They are decisions the user makes, so stop and present them with the evidence:

- The license is missing, reported as NOASSERTION, source-available (BUSL, FSL, Elastic, SSPL, Commons Clause, Sustainable Use), or copyleft in a way the delivery mode triggers: AGPL code we modify and host, or GPL code the client receives.
- A needed feature sits under enterprise or commercial terms.
- The project is archived, deprecated, in maintenance mode, or labeled not for production by its maintainers.
- The package name is not on the registry, its repo does not link back to it, or it has a malware advisory.
- The version you would pin has an unpatched critical or high advisory.
- It has install scripts you have not read.

## Red flags

| Thought | Reality |
|---|---|
| "I searched and found nothing, so I'll build it" | You searched one source. Check three source types and record them first. |
| "MIT and 300k weekly downloads, good enough" | Popularity is not a vet. Advisories, install scripts, canonical link, and maintainer count are separate rows, each with evidence. |
| "The base is LGPL, so the rebrand is fine" | Every module shipped alongside carries its own license. OCA `server-brand` is AGPL-3.0 at repo level and mixes AGPL-3 and LGPL-3 modules. |
| "GitHub says MIT" | GitHub reports one repo-level license. Folder splits (coss: AGPL root, MIT `apps/ui` declared only in its README and manifest) and Commons Clause terms (React Bits, reported as NOASSERTION) sit below it. |
| "The demo is tomorrow, skip the checks" | Apply the demo rule above. Tier 1 rows still run for everything installed. Skipping them entirely is never covered. |
| "I know this package name" | Frontier models still invent 3.6 to 5.0 percent of the package names they mention (2026 measurement). Look it up on the registry before writing an install command. |
| "It's the official SDK" | Official SDKs go stale (Midtrans) or ship without a license file (xendit-node). Check them like any other package. |
| "We'll just fork it" | A fork is the costliest integration mode. Try config, extension points, and patches first. |

## Environment

Several defaults depend on the tool version: dependency install-script blocking, release-age gates, `pnpm sbom`, `composer audit --abandoned`. Run `npm -v`, `pnpm -v`, and `composer --version` before relying on one. `references/vetting.md` names the version each needs.

## Related skills

- `react-site-stack`: which UI source owns which job. Jobs it routes are Tier 0.
- `ui-rework` Step 3b: any UI that arrives with an adopted component gets re-themed before commit.
- `site-teardown`: live websites as design references. That is a different question from adopting code.

Verified 2026-10-01. Registries, tools, and licenses change. Re-check sources and commands at use time, and treat every version, count, and price in the references as a dated example.
