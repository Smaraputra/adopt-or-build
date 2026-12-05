# Adopt or Build

<p align="center"><img src="docs/images/banner.png" alt="Hand-drawn banner reading Adopt or Build, beside a parcel with a luggage tag showing a tick and a cross." width="800"></p>

<p align="center">
<a href="https://github.com/Smaraputra/adopt-or-build/actions/workflows/validate.yml"><img src="https://img.shields.io/github/actions/workflow/status/Smaraputra/adopt-or-build/validate.yml?branch=main&style=flat-square&label=CI&labelColor=111111" alt="CI"></a>
<a href="https://github.com/Smaraputra/adopt-or-build/blob/main/LICENSE"><img src="https://img.shields.io/github/license/Smaraputra/adopt-or-build?style=flat-square&labelColor=111111&color=555555" alt="License: MIT"></a>
<a href="https://github.com/Smaraputra/adopt-or-build/commits/main"><img src="https://img.shields.io/github/last-commit/Smaraputra/adopt-or-build?style=flat-square&labelColor=111111&color=555555" alt="Last commit"></a>
<a href="https://agentskills.io/specification"><img src="https://img.shields.io/badge/Agent_Skills-spec-555555?style=flat-square&labelColor=111111" alt="Agent Skills spec"></a>
<a href="https://github.com/Smaraputra/agent-skills#install"><img src="https://img.shields.io/badge/Claude_Code-plugin-555555?style=flat-square&labelColor=111111" alt="Claude Code plugin"></a>
<a href="https://developers.openai.com/codex/skills"><img src="https://img.shields.io/badge/Codex-skills-555555?style=flat-square&labelColor=111111" alt="Codex skills"></a>
</p>

Vet a dependency with real evidence before it enters the project.

## Why

<p align="center"><img src="docs/images/how-it-works.png" alt="Flow diagram: frame the need, discover sources, vet rows, trial it, record, then adopt." width="800"></p>

"Install a package for X" is where supply-chain risk and abandoned code walk in. A name that looks right can be a copycat, a repo can outlive its license, and a template can phone home. This skill makes adoption a tiered vetting run with recorded evidence, so the decision is reproducible instead of a shrug.

## What it does

<p align="center"><img src="docs/images/before-after.png" alt="Before-and-after panels: what goes wrong without the skill and what it does instead." width="800"></p>

- Assigns a vetting tier by what the thing touches, not how small it looks: lockfile entries, ordinary libraries, then anything handling auth, payments, personal data or server-side storage.
- Gathers Tier 1 evidence for npm packages in one read-only script call: existence, license in manifest and repository, maintainers, install hooks, advisories, malware flags, provenance, archived status, human commits and README warnings.
- Covers discovery rules the same way: canonical name checks, copycat detection, and ecosystem-specific commands for pip, Composer and others in the references.
- Records the adoption decision as a table of rows with evidence, suitable for a PR description or a decision log.
- Separates "safe to adopt" from "does it carry a look", deferring the second question to UI skills where it belongs.

## By the numbers

<p align="center"><img src="docs/images/chart.png" alt="Bar chart: share of package names a model invented, 21.7 percent for open-source models in 2025, 5.2 percent for commercial models in 2025, 3.6 to 5.0 for 2026 frontier models." width="800"></p>

2025: [Spracklen et al., USENIX Security 2025](https://www.usenix.org/conference/usenixsecurity25/presentation/spracklen), averages over 16 models and 576,000 code samples. 2026: [Churilov, arXiv 2605.17062 v4](https://arxiv.org/abs/2605.17062v4) (9 Nov 2026), five frontier models, share of package mentions checked against live PyPI and npm.

## When it kicks in

- "Is there a library for parsing X? Pick a good one."
- "Should we use this starter template or build our own?"
- "Add this npm package" (before running `npm install`).
- "This SaaS API or a self-hosted option, which do we take?"

## Install

With the skills CLI (sends anonymous telemetry unless `DISABLE_TELEMETRY=1` is set):

```bash
npx skills add Smaraputra/adopt-or-build        # this project
npx skills add Smaraputra/adopt-or-build -g     # all projects
```

With Claude Code, as a plugin:

```text
/plugin marketplace add Smaraputra/agent-skills
/plugin install adopt-or-build@smaraputra-skills
```

Manually, copy `skills/adopt-or-build/` into `~/.claude/skills/`, `~/.agents/skills/`, or a project's `.agents/skills/` directory.

## Requirements

The npm tier-1 script needs bash, curl, jq and network access to the npm registry. The vetting method itself needs nothing.

## What's inside

```text
skills/adopt-or-build/
  SKILL.md                    tiers, the decision record, when each tier applies
  references/adoption.md      adoption rules beyond the first vetting pass
  references/discovery.md     finding candidates and confirming canonical names
  references/vetting.md       per-ecosystem evidence commands
  scripts/npm-tier1.sh        one-call Tier 1 evidence for npm packages
```

## Works well with

- [method-implementation](https://github.com/Smaraputra/method-skills): routes new dependencies here before installing.
- [react-site-stack](https://github.com/Smaraputra/react-site-stack): owns Tier 0 routing for components on the house stack.

## License

MIT
