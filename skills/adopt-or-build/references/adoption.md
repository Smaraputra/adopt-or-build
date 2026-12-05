# Adoption: integrating and editing third-party code

Commands checked on 2026-10-01 against the tools' help output or official docs.

## Integration modes, cheapest first

Pick the first row that works. Record why whenever you move down the table.

| Mode | Use when | Upgrade cost |
|---|---|---|
| Depend (install as a package) | It works as is, or through config | Lowest: bump, read the changelog |
| Extend (plugins, hooks, container bindings, child themes, custom modules) | The host has a seam where you need the change | Low: retest the seams on major versions |
| Wrap behind an adapter | A SaaS, payment provider, or SDK you might swap | Low: one file per vendor |
| Patch file | A small fix, ideally with an upstream PR open | Medium: re-applied on every bump |
| Copy-in registry (shadcn model) | UI you will restyle | You own it. Updates are manual diffs. |
| Template or starter (one-time clone) | A head start with no upstream tie | Nothing flows from upstream again |
| Vendor (copy source into the repo) | Tiny or abandoned code | High: you port every fix yourself |
| Fork with upstream tracking | A self-hosted app needing deep changes | Highest: recurring merges for its whole life |

## Editing order

Config, then an extension point, then a patch file, then a fork. Never edit `node_modules/`, `vendor/`, or core files in place: the next install or update erases the change silently.

### Extension points by ecosystem

| Ecosystem | Seam |
|---|---|
| Laravel | `php artisan vendor:publish --tag=<tag>` copies config, views, or migrations into the app. Published files never update themselves, so re-diff them after upgrades (`--force` overwrites). Override package views in `resources/views/vendor/<package>`. Swap or decorate services with `$this->app->bind(Contract::class, Impl::class)` and `$this->app->extend(Service::class, fn ($s, $app) => new Decorated($s))`. |
| WordPress | Never edit core, a parent theme, or a third-party plugin. Use actions and filters in your own plugin, and a child theme (`Template: <parent-folder>` in its `style.css`; same-named child templates override the parent's). |
| Odoo | A custom addon module: `_inherit` on models, `inherit_id` plus xpath on views, `t-inherit` on OWL templates, asset bundles for styles. |
| Frappe / ERPNext | `bench new-app <app>`, `bench --site <site> install-app <app>`, override through `hooks.py`. |
| Next.js / React libraries | Composition, props, render slots, and CSS variables before patching. |

### Patching a dependency

```bash
# pnpm
pnpm patch <pkg>@<version>          # prints a temp directory; edit files there
pnpm patch-commit <temp-dir>        # writes patches/<pkg>@<version>.patch and registers it
pnpm patch-remove <pkg>@<version>   # undo
```

Never patch a dependency's `package.json` to change its dependencies. Use pnpm `overrides` instead.

```bash
# Composer: cweagans/composer-patches 2.x
composer require cweagans/composer-patches:^2.0
# Declare patches in patches.json (or extra.patches in composer.json), commit patches.lock.json
composer patches-relock     # after changing the patch list
composer patches-repatch    # re-apply
composer patches-doctor     # diagnose
```

For a larger Composer change, point a VCS repository at your fork and require it with an alias (`"vendor/pkg": "dev-fix as 1.0.x-dev"`). Keep the fork's package `name` unchanged or the override stops resolving.

Python has no native patch command. Fork and pin to a full commit hash: `uv add git+https://github.com/<org>/<fork> --rev <full-sha>`, or `pkg @ git+https://github.com/<org>/<fork>.git@<full-sha>` for pip.

patch-package only matters for npm or Yarn 1 projects. Its last release was in 2023.

On every version bump: confirm each patch still applies and is still needed. Delete it once upstream ships the fix.

### Fork hygiene

```bash
git remote add upstream <upstream-url>
git fetch upstream --tags
git merge <upstream-release-tag>     # merge release tags, not arbitrary main commits
```

- Put new code in your own directories and touch upstream files only at seams. One concern per commit.
- Send generic fixes upstream as PRs, then drop your copy when they land.
- On a fork shared with a client, merge. Rebase only a private patch stack.
- Prefer a subtree (`git subtree add -P <dir> <repo> <ref>`) over a submodule for code the client receives: a subtree is a plain directory, while a submodule needs `--recurse-submodules` on every clone and is easy to break.
- Keep an `UPSTREAM.md` at the repo root:

```markdown
# Upstream

Upstream: <url>
Base: <tag or full commit sha>, adopted YYYY-MM-DD
License: <SPDX id>, obligations: <notices, source offer, attribution>

## Modified upstream files
| File | Why | Upstream PR |

## Exit plan
Replacement candidate, data export path, adapter boundary, effort estimate.
```

Apache-2.0 section 4(b) and GPL/AGPL section 5(a) also require a notice inside each modified file saying it was changed (GPL: with a relevant date).

## Starters and templates

Creating the project:

```bash
pnpm create next-app --example <name-or-github-url> my-app
pnpm dlx shadcn@latest init --template next -b base
npx tiged <user>/<repo>#<tag-or-sha> my-app       # maintained fork of degit
gh repo create my-app --template <owner>/<repo> --private
laravel new my-app --using=<vendor>/<kit>
```

A GitHub template gives a single commit with unrelated history: you cannot merge from the template later, so treat it as a one-time copy.

Then, in order:

1. **License.** Confirm the starter's license allows this client, and a second client if you plan to reuse it. Paid templates often limit this.
2. **Strip** demo routes, content, images, mock data, analytics IDs, and example env values. Run `pnpm dlx knip` to find unused files, dependencies, and exports.
3. **Rename** everywhere: package name, app name, metadata, favicon, OG images, README. Grep for the template's name and its author's name.
4. **Audit and upgrade now**, while nothing depends on the old versions: `pnpm outdated`, `pnpm audit`, `pnpm licenses list`, or `composer outdated --direct`, `composer audit`, `composer licenses`.
5. **Replace the identity**: tokens, fonts, logo, copy, imagery. A starter's default look is someone else's design, so it goes through `ui-rework` Step 3b and the `anti-slop-checklist` like any other borrowed UI.
6. **Restore the gates**: lint, typecheck, tests, CI, and Renovate or Dependabot.
7. **First commit** names the source: `chore: import <template>@<sha>`.

## Copy-in UI (shadcn and its registries)

- Installed items are your code. Nothing updates automatically.
- Compare with upstream before changing: `pnpm dlx shadcn@latest add <item> --diff [path]`. `--view` prints the files and `--dry-run` summarizes. The standalone `shadcn diff` command is deprecated.
- To take an upstream update: commit first, re-add with `--overwrite`, then re-apply your edits from the git diff.
- Retokenize on arrival: map colors, radius, spacing, and fonts onto the project's CSS variables. No hardcoded values left in component files.
- Install only variants matching the project's primitive layer. Some registries ship both Base UI and Radix variants. `migrate radix` consolidates Radix imports and does not convert anything to Base UI.
- Registry licenses differ (shadcn and Base UI are MIT, the coss repo is AGPL with MIT `apps/ui`, React Bits is MIT plus Commons Clause, premium registries need keys). Check per registry, as in `vetting.md`.

## Shipping obligations

- Keep upstream LICENSE, NOTICE, and copyright headers. Ship a `THIRD_PARTY_NOTICES` file with client deliverables.
- MIT and BSD: the notice travels with all copies or substantial portions.
- Apache-2.0: include the license, carry NOTICE contents, mark modified files.
- GPL: handing modified code to a client conveys it. The client receives the source and full GPL rights, and you cannot add restrictions to the GPL parts.
- AGPL section 13: if you modify it and host it, offer the corresponding source to every network user. Link to the exact deployed commit.
- Source-available terms (BUSL, Sustainable Use, Commons Clause, Elastic, SSPL) can bar hosting for clients outright. n8n's license limits use to the licensee's own internal business purposes.
- Trademarks: forks usually must rename and drop upstream logos (Mastodon, Mozilla, and the WordPress Foundation all say so in their trademark policies). Describe the origin factually: "based on X".
- SBOM for handoff: `pnpm sbom --sbom-format cyclonedx` on pnpm 11 or later, otherwise `npx @cyclonedx/cdxgen -o sbom.json`.

These are working rules, not legal advice. When a client contract or an AGPL or GPL obligation is in play, say so and suggest the user confirm with counsel.

## SaaS and payment APIs

- Define a port in your own types (for example `PaymentGateway`) with one adapter per vendor. Vendor SDK imports stay inside the adapter file.
- When the official SDK is thin, stale, or unlicensed, call the REST API with a typed client: `npx openapi-typescript ./openapi.yaml -o ./src/lib/<vendor>/schema.d.ts` plus `openapi-fetch`, or a small hand-typed client when no spec exists.
- Webhooks: verify the signature on the raw request body, keep the timestamp tolerance on, dedupe by event ID (delivery order is not guaranteed), return 2xx fast and do work in a queue, exempt only the webhook route from CSRF, and re-fetch status from the API rather than trusting the payload alone.
- Idempotency: send an idempotency key on every create call the vendor supports, and enforce a unique constraint on `(provider, event_id)` on your side.
- Keys: sandbox and live keys per environment, restricted keys where offered, nothing committed, separate webhook secrets per endpoint and mode.

## Keeping it healthy

- Commit every lockfile, including `patches.lock.json`. CI installs with `pnpm install --frozen-lockfile` or `composer install`.
- Use a release-age gate where the tool supports it (pnpm `minimumReleaseAge`, Renovate `minimumReleaseAge`, Dependabot `cooldown`) so a freshly hijacked release is not pulled in on day one.
- Renovate: `{"extends": ["config:best-practices"]}` is a sound default. Dependabot's pnpm support tracks pnpm major versions with a lag, so check its supported-ecosystems page before relying on it for a new pnpm major.
- Watch upstream releases (GitHub Watch, Custom, Releases) and run `pnpm audit` or `osv-scanner scan -r .` in CI.
- Re-vet adopted Tier 2 components every quarter: maintainer activity, license changes, open advisories, fork or patch drift. Update `UPSTREAM.md` and the decision record.
