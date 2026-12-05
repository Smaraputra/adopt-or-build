# Adopt or Build

Vet a dependency with real evidence before it enters the project.

![validate](https://github.com/Smaraputra/adopt-or-build/actions/workflows/validate.yml/badge.svg)

## Why

"Install a package for X" is where supply-chain risk and abandoned code walk in. A name that looks right can be a copycat, a repo can outlive its license, and a template can phone home. This skill makes adoption a tiered vetting run with recorded evidence, so the decision is reproducible instead of a shrug.

## What it does

- Assigns a vetting tier by what the thing touches, not how small it looks: lockfile entries, ordinary libraries, then anything handling auth, payments, personal data or server-side storage.
- Gathers Tier 1 evidence for npm packages in one read-only script call: existence, license in manifest and repository, maintainers, install hooks, advisories, malware flags, provenance, archived status, human commits and README warnings.
- Covers discovery rules the same way: canonical name checks, copycat detection, and ecosystem-specific commands for pip, Composer and others in the references.
- Records the adoption decision as a table of rows with evidence, suitable for a PR description or a decision log.
- Separates "safe to adopt" from "does it carry a look", deferring the second question to UI skills where it belongs.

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
