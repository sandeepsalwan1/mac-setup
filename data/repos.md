# Public setup sources

The setup uses released tools and snapshots each repository's authored skill folder. Some skills are adapted for this setup. The commits below record imported skills and inspected source references. The source table records the revision used for each snapshot. FirstMate records the inspected upstream source; fresh bootstrap tracks its public default branch.

| Repository | Commit | Use |
| --- | --- | --- |
| [kun](https://github.com/kunchenguid/kun) | `0f39e17ee777e1ad31e469b8927b3ab3660f1dae` | Kun skill unchanged |
| [firstmate](https://github.com/kunchenguid/firstmate) | `8bfcc8832d002f6d864d0ecd1454b2ee41f96808` | FirstMate source; its internal stow stays separate from personal skills |
| [no-mistakes](https://github.com/kunchenguid/no-mistakes) | `21e899784b6319ed095f184aa8e812c9bb7ee26c` | Authored skill snapshot from the source repository |
| [lavish-axi](https://github.com/kunchenguid/lavish-axi) | `952b80866d6076773667e1b2ff2abe22eb79fd97` | Lavish 0.1.100; skill matches the released package |
| [backpass](https://github.com/kunchenguid/backpass) | `c8188257c9bbaccaa715f00ce209197b1ca0caec` | Released 0.1.46 memory maintenance tool |
| [dotfiles](https://github.com/kunchenguid/dotfiles) | `9a4a6387d0dd6f4bf9b8a5a732b406916bbbf95d` | Upstream configuration reference |
| [quota-axi](https://github.com/kunchenguid/quota-axi) | `b0640f79e26c44d7ddb84c094085665c70ff5cef` | Quota 0.1.70; skill matches the released package |
| [compact-adviser](https://github.com/kunchenguid/compact-adviser) | `26bbe42e8459535aae2cd6af0c6c384f97e3d93f` | Compaction advice tool |
| [treehouse](https://github.com/kunchenguid/treehouse) | `f168807c583ec3afaec7635806b3688d5530e945` | Nix package v3.1.8 |
| [chrome-devtools-axi](https://github.com/kunchenguid/chrome-devtools-axi) | `1dbdac1ca1122e1d2b76d889bbc8a2dd2eb2dcd7` | Released 0.1.46; skill unchanged |
| [gh-axi](https://github.com/kunchenguid/gh-axi) | `c54fcfb39deb142d4565450b2a45e04585435b44` | GitHub 0.1.52; skill matches the released package |
| [vision](https://github.com/kunchenguid/vision) | `acf4d656188e55ce9633774e4d0c848e9ae49a02` | Visual review skill |
| [tasks-axi](https://github.com/kunchenguid/tasks-axi) | `9401ff899c0d1d8ae6b4fd8727b9025abda2032c` | Tasks skill and npm tool |
| [davidondrej/skills](https://github.com/davidondrej/skills) | `8605863f211961c96208fe625d4024609cd7dbd5` | distribute-skill-to-all-agents, adr-verbatim, anti-sleep, better-prompt, read-all-adrs, remind, stop-overthinking, teach, global-agent-guardrails, and shared command hooks |
| [shadcn](https://github.com/shadcn-ui/ui/tree/main/skills/shadcn) | `dd41d19e2f80ff6891951f7ced74c2c9a650b065` | Chat and design-system guidance refreshed; local invocation and styling adaptations retained |
| [backnotprop/pstack](https://github.com/backnotprop/pstack) | `bbaa5b7bda485899fea590e6828071d210e36e72` | 12 namespaced skills from the primary source |
| [cursor/plugins](https://github.com/cursor/plugins/tree/main/pstack) | `398a4386fc824cb5e5aa538b156fccc93c73857a` | Inspected Pstack mirror; primary source comes from backnotprop/pstack |

## Released tool pins

These exact pins match the setup manifests. The global
manifest is `home/npm-globals.txt`; Pi extensions are in `home/.pi/agent/settings.json`.

| Tool | Pinned release |
| --- | --- |
| npm | 12.2.2 |
| acpx | 0.22.0 |
| backpass | 0.1.46 |
| chrome-devtools-axi | 0.1.46 |
| chrome-devtools-mcp | 1.13.0 |
| gh-axi | 0.1.52 |
| lavish-axi | 0.1.100 |
| quota-axi | 0.1.70 |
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
  match the source reviewed on November 11. Keep the local skill metadata and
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
