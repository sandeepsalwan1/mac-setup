# Public setup sources

The setup uses released tools and snapshots each repository's authored skill folder. Some skills are adapted for this setup. The commits below record imported skills and inspected source references. The source table records the revision used for each snapshot. FirstMate records the inspected upstream source; fresh bootstrap tracks its public default branch.

| Repository | Commit | Use |
| --- | --- | --- |
| [kun](https://github.com/kunchenguid/kun) | `3a80b96baa9b3a3fb1c8e2ebb19ff5ccad95755e` | Kun skill unchanged |
| [firstmate](https://github.com/kunchenguid/firstmate) | `8bfcc8832d002f6d864d0ecd1454b2ee41f96808` | FirstMate source; its internal stow stays separate from personal skills |
| [no-mistakes](https://github.com/kunchenguid/no-mistakes) | `355181372f24b5d9ecefeafe4349693fc485bb2f` | Authored skill snapshot from the source repository |
| [lavish-axi](https://github.com/kunchenguid/lavish-axi) | `952b80866d6076773667e1b2ff2abe22eb79fd97` | Lavish 0.1.100; skill matches the released package |
| [backpass](https://github.com/kunchenguid/backpass) | `2052eac4b2c2340f01df0fd543c269a915e7dcd6` | Released 0.1.47 memory maintenance tool |
| [dotfiles](https://github.com/kunchenguid/dotfiles) | `9a4a6387d0dd6f4bf9b8a5a732b406916bbbf95d` | Upstream configuration reference |
| [quota-axi](https://github.com/kunchenguid/quota-axi) | `2463d787e05598a4d465ee8635aa50116834c1c5` | Authored quota skill; the installed CLI pin is listed below |
| [compact-adviser](https://github.com/kunchenguid/compact-adviser) | `26bbe42e8459535aae2cd6af0c6c384f97e3d93f` | Compaction advice tool |
| [treehouse](https://github.com/kunchenguid/treehouse) | `f168807c583ec3afaec7635806b3688d5530e945` | Nix package v3.1.8 |
| [chrome-devtools-axi](https://github.com/kunchenguid/chrome-devtools-axi) | `e330876c77a2af3120ba875f09bdfba05b068055` | Released 0.1.46; skill unchanged |
| [gh-axi](https://github.com/kunchenguid/gh-axi) | `b7714230af6be0ebd09b992ff903fdb2a96360d2` | Authored GitHub skill; the installed CLI pin is listed below |
| [vision](https://github.com/kunchenguid/vision) | `acf4d656188e55ce9633774e4d0c848e9ae49a02` | Visual review skill |
| [tasks-axi](https://github.com/kunchenguid/tasks-axi) | `9401ff899c0d1d8ae6b4fd8727b9025abda2032c` | Tasks skill and npm tool |
| [davidondrej/skills](https://github.com/davidondrej/skills) | `8605863f211961c96208fe625d4024609cd7dbd5` | distribute-skill-to-all-agents, adr-verbatim, anti-sleep, better-prompt, read-all-adrs, remind, stop-overthinking, teach, global-agent-guardrails, and shared command hooks |
| [shadcn](https://github.com/shadcn-ui/ui/tree/main/skills/shadcn) | `c666d3cf934de461faf5ebfb24717cf06ab3bbd5` | UI SDK, CLI, chat and design-system guidance; local invocation and styling adaptations retained |
| [backnotprop/pstack](https://github.com/backnotprop/pstack) | `dc4938dcef15a2b1417cc5457a2e3a5b1bdade37` | 12 namespaced skills from the primary source |
| [cursor/plugins](https://github.com/cursor/plugins/tree/main/pstack) | `d8673a0a0bdd7a08a73751ab4563b884f3bd621c` | Inspected Pstack mirror; primary source comes from backnotprop/pstack |

## Released tool pins

These exact pins match the setup manifests. The global
manifest is `home/npm-globals.txt`; Pi extensions are in `home/.pi/agent/settings.json`.

| Tool | Pinned release |
| --- | --- |
| npm | 12.2.2 |
| acpx | 0.22.0 |
| backpass | 0.1.47 |
| chrome-devtools-axi | 0.1.46 |
| chrome-devtools-mcp | 1.13.0 |
| gh-axi | 0.1.53 |
| lavish-axi | 0.1.100 |
| quota-axi | 0.1.74 |
| tasks-axi | 0.2.6 |
| @earendil-works/pi-coding-agent | 1.5.2 |
| pi-web-access | 0.47.0 |
| @ryan_nookpi/pi-extension-codex-fast-mode | 0.2.9 |
| compact-adviser | 0.1.15 |

## Compatibility choices

- Treehouse v3.1.8 uses the Go module path `/v3`. Its lock entry was
  regenerated with `nix flake update treehouse`; all other Nix inputs and the
  Neovim lockfile are preserved.
- Chrome DevTools AXI 0.1.46 reuses the existing personal Chrome bridge.
  The 1.13.0 backend passes the isolated native Chrome test. `home.nix` selects
  the versioned command link, so an obsolete module path cannot override it.
- Quota AXI's packaged skill matches the tracked skill, including
  Higgsfield support.
- Pi 1.5.2 requires Node 22.19.0 or newer. Native maintenance commands and the
  scoped Pi wrapper are checked against this release.
  Upstream removed `npm-shrinkwrap.json` in
  1.0.1, so the exact npm pin freezes Pi's version but not every transitive dependency.
- The installer repairs Pi's pinned undici 8.10.2 to 8.12.3 with native npm
  commands and preserves the vendor manifest. Pi extension roots use the same
  npm override. npm 12.2.2 avoids an installation failure in npm 10.
- Codex fast mode 0.2.9 includes GPT-6 and GPT-6.1 Sol support and drops fast mode for
  GPT-5.4. This only changes the extension's model list; normal Pi model access stays
  with the selected provider.
- FirstMate bootstrap still clones its public default branch only when the target
  path is free. Repeated bootstrap runs preserve an existing checkout.
- David Ondrej's nine skills use the pinned source with local integration notes.
  Local copies normalize punctuation, omit the generic `triggers` field, and avoid
  replaying private context in Remind.
  The distribution skill documents the managed Mac linker. Guardrails retains
  this setup's existing policy and paths in `MAC-SETUP.md`. Each folder
  includes the upstream MIT license. The [Teach format files](https://github.com/davidondrej/skills/tree/8605863f211961c96208fe625d4024609cd7dbd5/skills/thinking-and-docs/teach)
  are included.
  Anti-sleep makes its launcher executable and names its unused retry counter `_attempt`.
  On November 11, ADR naming guidance was refreshed from
  `davidondrej/skills@0a83467417fec443c47268f703660494727bee5a`.
  Teach and distribution retain their authored copies after upstream removal;
  guardrails retain this setup's policy. Other retained content is unchanged.
- Shadcn's chat rules, design-system guides, showcase assets, and coverage script
  match the pinned source, including UI SDK guidance. Keep the local skill metadata and
  existing `cn` import convention.
- The 12 selected Pstack skills use the original backnotprop source. The Cursor
  mirror matched 10 entries and used Cursor-specific paths for the two verification guides. The snapshots
  retain the MIT license and supporting files. They use the `pstack-` namespace
  and allow skill discovery by description. References to retired skills are
  replaced with the underlying step. TypeScript examples retain the local corrections
  for duration validation and literal inference. `scripts/pstack-experiment` controls discovery.
- Shared hooks track the reviewed David Ondrej source with the local policy
  retained: targeted `rm` and `sudo rm` stay allowed; malformed input and
  missing patterns fail closed. The suite covers all three upstream payload
  shapes, literal Markdown heredocs, and named or spaced fork bombs.
