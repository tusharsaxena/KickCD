# Dependencies

Everything you need installed to build, run, test or release **Ka0s KickCD**, with commands that
work on the collection's development environment: **WSL2 / Ubuntu 24.04**.

Read only the group you need. **Players** need nothing beyond the game. **Contributors** need the
toolchain in [Development](#development). Nobody needs a graphics stack.

This file answers *what to install*. [`docs/testing.md`](docs/testing.md) answers *how to verify*.
Neither repeats the other (documentation-§7).

---

## Runtime (in-game)

**World of Warcraft: Retail or WoW Forever. Nothing else.** One unsuffixed `KickCD.toc` carries
both numbers, `## Interface: 120107, 16001` (Retail 12.1.7 Midnight, WoW Forever 1.60.1), and no
load-gating line (toc-file-§3, the roster's `Retail · Forever`). What one client lacks or has in a
shape of its own (the Cooldown Manager gate, the empowered-cast routes, the default lists, the rank
resolver, Feral Charge's form override) is gated per feature, in `docs/ARCHITECTURE.md`'s
per-client feature table (clients-§4).

- `KickCD.toc` declares **no** `## Dependencies` line, so no addon is required.
- `KickCD.toc` declares `## OptionalDeps: Ace3, LibStub, CallbackHandler-1.0, LibSharedMedia-3.0,
  LibDataBroker-1.1, LibDBIcon-1.0, LibCustomGlow-1.0, EllesmereUI`.
  Every one of those but EllesmereUI is **vendored** under `libs/` and committed (the `# Libraries` block of `KickCD.toc`,
  `libs/AceAddon-3.0/`, `libs/LibStub/`, `libs/CallbackHandler-1.0/`, `libs/LibSharedMedia-3.0/`,
  `libs/LibCustomGlow-1.0/`), so `OptionalDeps` only affects **load order** when the player happens
  to have a standalone copy — it is not an install instruction. `libs/LibKa0s/` is vendored the
  same way and is deliberately absent from `OptionalDeps`, because no standalone copy of it exists
  to defer to. LibCustomGlow-1.0 is never called directly: `LibKa0s-Glow-1.0`
  (`core/GlowSetup.lua`) resolves it at call time.
  Ace3: WoWUIDev/Ace3@ac3d1225 (untagged master; LibKa0s#76).
- EllesmereUI is a separate addon, never vendored and never required: it is listed only so it
  loads first when the player has it, because the vendored `LibKa0s-Skin-1.0` offers it the owner
  at file load (`core/SkinSetup.lua`) and its skin provider reads it only when the Skin tab's
  source is set to it. Without it, every other skin still works.
- Client version: `KickCD.toc`'s first line is `## Interface: 120107, 16001` — WoW 12.1.7 (Midnight)
  and WoW Forever 1.60.1, pinned by `tests/test_client_shape.lua`.
- The addon **MUST NOT** fetch a library at build time; vendoring is the rule (library-stack,
  packaging). Listing a library above does not license fetching it.

**Large data: none** (performance-§14). KickCD has no LoadOnDemand dependency and reads neither
ForeverDB nor QuestieDB, so it schedules no large load and its diagnostics report has no load line.
Its SavedVariables are one AceDB profile store (`KickCDDB`) and the perf capture store
(`KickCDPerfDB`), read at `OnInitialize`. `tests/run.lua` declares the kit's `test_foreverdb_loads`
suite, which holds the tree to that.

---

## Development

The whole contributor toolchain. There is no build step and no compiler.

| Tool | Version | Why it is needed (evidence) |
|---|---|---|
| **Lua 5.1** | **5.1 exactly — not 5.2+** | `tests/_kit/loader.lua`'s `Loader.load` calls `setfenv(chunk, makeEnv(mocks))` to sandbox each source file. `setfenv` was **removed in Lua 5.2**, so the harness does not merely prefer 5.1, it will not run on anything newer. |
| **`lua` on `PATH`** | same 5.1 binary | `tests/test_list_mode.lua`'s `listOutput` re-invokes the runner as a child process: `io.popen("lua " .. T.root .. "/tests/run.lua --list")`. The command is literally `lua`, so `lua5.1` alone on `PATH` is not enough. |
| **luacheck** | any recent (1.2.0 here) | The lint gate. `.luacheckrc` is a full config for it (`std = "lua51"`, its `read_globals` list); `docs/testing.md`'s opening paragraph names `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` as half the green commit gate. Pinning a version would be false precision — the config uses no version-specific feature. |
| **`ka0s-bounded`** | shipped with the dev-copilot plugin | `~/.claude/dev-copilot/bin/ka0s-bounded` bounds a command's time and memory (exit 124 time limit, 137 killed). The lint gate runs through it, because `luacheck` loads no kit and dev-copilot's bounded-runs hook refuses it bare; `lua tests/run.lua` is bounded by the kit itself. |
| **git** | any recent | The repo, obviously — but also a **test dependency**, inside the green gate itself: four suites read the tracked file set with `git ls-files` (`tests/test_lintconfig.lua`'s `trackedLua`, `tests/test_source_style.lua` (the case *no authored file falls back to the global print*), `tests/test_doc_structure.lua`'s `trackedMarkdown`, `tests/test_icongrid_glow_knobs.lua`'s Lua scan) and fail rather than pass when they cannot. So do the vendored kit's own suites and helpers: `test_eol`, `test_layout_cap`, `test_prose`, `test_toc_paths` (kit revision 68, the TOC comment path gate) and the readers behind `test_client_globals`, `test_skin_values` and `tests/test_glyphs.lua`. The vendored gate `tests/_kit/vendor_sync.lua` (driven by `tests/test_vendor_sync.lua`, four statements under its header) shells out with `git -C "%s" %s` to read the LibKa0s sibling checkout's tag — the tag named by the provenance line in **`CLAUDE.md`**, not `README.md` — and [docs/testing.md](docs/testing.md#verifying-the-vendored-copies) documents the four `diff -r` vendored-copy checks. |
| **POSIX `ls`, `diff`, `sh`, `nproc`** | coreutils / diffutils, any recent | `tests/test_coresetup.lua` (the case *no addon file emits a bare "secret" sentinel of its own*), `tests/test_slash_style.lua`'s `luaFiles`, `tests/test_mediasetup.lua` (the declared-icons scan) and `tests/test_options_panel.lua` (the `IdList(` scan) enumerate source files with `io.popen("ls ...")`, and `tests/test_doc_structure.lua`'s `bundleFiles` lists the audit bundles the same way; `--jobs auto` sizes its shards with `nproc` (or `sysctl -n hw.ncpu`; one job when neither answers) and `/proc/meminfo` (`tests/_kit/framework.lua`, `cpuCount`), and runs them as backgrounded `sh` children joined with `wait`; the vendored-copy gate in [docs/testing.md](docs/testing.md#verifying-the-vendored-copies) is four `diff -r` invocations. All of them ship with Ubuntu — listed so a minimal container image is not a mystery failure. |
| **bash** + `awk`, `sed`, `grep`, `tr`, `date` | any recent | `tests/_kit/run-automated-tests.sh`'s shebang is `#!/usr/bin/env bash` — the vendored consolidated runner that produces every `docs/automated-tests/<stamp>/` bundle. It drives the four suites and formats their output with those coreutils; bash itself is **not** needed for the plain `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` / `lua tests/run.lua` gate, but `grep` is: `tests/test_layers.lua`'s `calls` shells out to `grep -rn` over `core/`, `modules/` and `settings/` to find every `SetFrameStrata(` / `SetFrameLevel(` line. Never edit it — it is vendored from `../LibKa0s/testkit`. |
| **lizard** | any recent (1.24.0 here) | Drives the `complexity` suite of the automated-test runner with the exact invocation the standard fixes (performance-§10). The harness also runs the kit's `test_lizard_sighted` (its row in `tests/run.lua`'s suite list), whose end-to-end case shells out to `lizard` and skips when it is not on `PATH`. **Optional** — absent `lizard` means the report is stale and one case skips, not that the addon is broken. |
| **python3** | **3.8+**, standard library only | `CLAUDE.md`'s green gate runs `python3 -m unittest discover -s tools/seeds -p 'test_*.py'` (SF-GATE-01): the seed tool's offline tests (`tools/seeds/test_seeds.py`, `tools/seeds/test_forever.py`). 3.8 is the floor `tools/seeds/seeds.py`'s `from __future__ import annotations` sets. Ubuntu 24.04 ships it, so there is nothing to install. The seed check itself, and its network needs, are in [Release / assets](#release--assets). |

`file` is worth having for one documented troubleshooting path — `docs/testing.md`, *When these diffs are supposed to be non-empty*, uses
`file -b <path>` to establish which side of a CRLF divergence drifted — but nothing requires it.

### Install (WSL2 / Ubuntu 24.04)

```bash
# Lua 5.1 + luacheck
sudo apt install -y lua5.1 luarocks
sudo luarocks install luacheck

# lizard — via pipx, NOT pip (see the note below)
sudo apt install -y pipx
pipx ensurepath          # then restart the shell, or: source ~/.bashrc
pipx install lizard

# git, ls, diff, file are present on a stock Ubuntu; if not:
sudo apt install -y git coreutils diffutils file
```

The `lua5.1` package registers the `lua-interpreter` alternative, so `/usr/bin/lua` resolves to the
5.1 binary and the `lua` spelling `tests/test_list_mode.lua` needs works out of the box. If `lua`
is missing while `lua5.1` is present, point it at 5.1:

```bash
sudo update-alternatives --set lua-interpreter /usr/bin/lua5.1
```

> **`pip install lizard` fails on Ubuntu 24.04, and the error looks like your mistake.** 24.04 marks
> its system Python **`EXTERNALLY-MANAGED`** (PEP 668), so `pip` refuses to install into it. Use
> `pipx`, as above — it is the working instruction, not a preference. The documented alternative,
> if you want `lizard` in your user site-packages rather than its own venv, is
> `pip3 install --user --break-system-packages lizard`; it does what its name says, so prefer `pipx`.

### Verification

One line per tool. Run them from the repo root after installing.

```bash
lua -v                # Lua 5.1.x   <- must say 5.1
lua5.1 -v             # Lua 5.1.x
luacheck --version    # Luacheck: 1.x  /  Lua: PUC-Rio Lua 5.1
lizard --version      # 1.x
python3 --version     # Python 3.8 or newer
git --version         # git version 2.x
diff --version        # diffutils
```

If `lua -v` reports 5.4, the harness will fail on `setfenv` and nothing else will make sense —
fix that first.

---

## Release / assets

**Nothing here is needed to build, run or test the addon.** You can fix a typo, run the full suite
and open a PR with only the Development group installed.

- **Packaging is a hosted service, not local software.** `.pkgmeta` is consumed by the
  **BigWigs packager** that CurseForge runs on tag push; it sets `package-as: KickCD` and the
  `ignore:` list and declares **no externals**, because the libraries are
  vendored. There is nothing to install and no packaging script to run locally — the repo's only
  script it carries besides the seed check below is the vendored test runner
  `tests/_kit/run-automated-tests.sh` (Development, above), and there is no `.ps1`, no `Makefile`
  and no CI workflow.
- **Asset tooling: Pillow, and only to REGENERATE one file.** `media/logos/` and
  `media/screenshots/` hold committed binaries, and they are **shipped assets, not build outputs** —
  nothing regenerates them during a build, a run or a test, so no image toolchain is a dependency of
  the addon. One of them has a **recipe** rather than a provenance story:
  `media/logos/kickcd.logo.128.tga` is generated from the 2000×2000 `.png` beside it by the fixed
  two-line recipe `layout-§4` states, so it is reproducible rather than an export whose settings
  somebody has to remember:

  ```bash
  python3 -c "from PIL import Image; Image.open('media/logos/kickcd.logo.png').convert('RGBA').resize((128, 128), Image.LANCZOS).save('media/logos/kickcd.logo.128.tga', format='TGA')"
  ```

  `convert("RGBA")` is what makes it 32 bpp and Pillow's TGA writer emits image type 2
  (uncompressed) for this call — both are MUSTs, because an `IconTexture` in the wrong format draws
  nothing and raises nothing (anti-pattern #82). `tests/test_launcher.lua` reads the header bytes
  and fails on either. Install with `sudo apt install -y python3-pil` (10.2.0 here) **only if you
  are regenerating the logo**: the recipe runs the system `python3`, and `pip install Pillow` fails
  on Ubuntu 24.04's `EXTERNALLY-MANAGED` marker (PEP 668, the note above). The committed file is
  what ships, and the green gate never touches Pillow.

  The monospace face and the shared icon set are **not this addon's assets at all**: they arrive
  inside the vendored LibKa0s payload at `libs/LibKa0s/media/`, with the OFL license beside the
  font, and the tool that produces them lives in the LibKa0s repo. One copy for the collection, one
  license to track — `media/fonts/` used to hold a duplicate here and no longer exists.
- **The seed check: Python 3.8+, the network, and wago.tools.** `tools/seeds/seeds.py` re-validates
  `defaults/Spells.lua` against one pinned Retail build of the client's DB2 tables (KickCD#39,
  `clients-§10`), driven by `/dev-copilot:wow-validate-seeds KickCD retail` through
  [docs/validate-seeds.md](docs/validate-seeds.md). With `--flavor forever` the same tool, through
  `tools/seeds/forever.py`, derives `defaults/Spells_Forever.lua` from one pinned WoW Forever build
  (`/dev-copilot:wow-validate-seeds KickCD forever`). Python **3.8** or newer, **standard library
  only** (`argparse`, `csv`, `gzip`, `json`, `urllib`, …), so no `pip install` and no virtualenv;
  3.8 is the floor because the file's `from __future__ import annotations` is what lets it write
  `dict | None` annotations on an older interpreter. A run that is not `--replay` needs HTTPS to
  **wago.tools** (a community site that extracts each build's tables; the tool sends the
  `KickCD-seed-validation` User-Agent, because the site answers urllib's default with HTTP 403) and
  caches about 75 MB a Retail build (about 20 MB a Forever one) in the git-ignored `tools/seeds/.cache/`. A frozen bundle under
  `docs/seed-research/` replays offline. Its tests are `python3 -m unittest discover -s tools/seeds
  -p 'test_*.py'`, offline, and they **are** part of `CLAUDE.md`'s green gate (SF-GATE-01), so a
  contributor needs `python3` 3.8+ (Ubuntu 24.04 ships it; `python3 --version`) even without
  running the seed check itself. The network and wago.tools are needed only for a run that is not
  `--replay`; `.pkgmeta` keeps `tools/` out of the package.
- **No Node.** Stated positively so nobody goes looking. Python appears three times: `lizard` in Development
  above and Pillow for the logo recipe are optional, and the seed check just above is optional
  apart from its offline tests, which the green gate runs.
- **The LibKa0s sibling checkout** (`../LibKa0s`) is not software you install, but the vendored-copy
  gate in [docs/testing.md](docs/testing.md#verifying-the-vendored-copies) cannot run without it, and
  `tests/_kit/vendor_sync.lua` degrades to a skip when it is absent. Clone it next to this repo if you touch `libs/LibKa0s/`.

---

## Am I set up correctly?

The exact commands this repo is verified with. All run from the repo root.

```bash
~/.claude/dev-copilot/bin/ka0s-bounded luacheck .   # must be 0 warnings, 0 errors
lua tests/run.lua                                   # must exit 0, all cases passing
KA0S_KIT_CLIENT=forever lua tests/run.lua           # the same suite as WoW Forever: green too
lua tests/run.lua --jobs auto                       # sharded: every suite stands on its own (Retail)
KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs auto   # and on WoW Forever
python3 -m unittest discover -s tools/seeds -p 'test_*.py'   # the seed tool's offline tests: OK
bash tests/_kit/run-automated-tests.sh --suite complexity   # the sighted complexity suite (kit 35); recorded in each run bundle
                                                    # from kit 41 a crashed or bounded lizard run is a complexity fail with
                                                    # zeroed figures and a crashed bucket (crashedFiles), never a pass
```

The first six are the **green commit gate**, as `CLAUDE.md` writes it: KickCD ships on Retail and
WoW Forever, so its suite runs under both kit profiles (clients-§6), once whole and once sharded
(`--jobs auto`, [docs/testing.md](docs/testing.md#suite-order-and---jobs)), and the seed tool's offline
tests run beside it (SF-GATE-01). The seventh is a **release** checkpoint and is deliberately **not**
a commit gate (performance-§10). What each one means, what to do when one goes
red, and the vendored-copy diffs that run alongside them are all in
[`docs/testing.md`](docs/testing.md).

---

## Keeping this file honest

Checked at release with the rest of the doc set (documentation-§5). A new script, a new `require`,
a new `io.popen` target, or a dropped tool changes **this file in the same change** — a dependency
list that is wrong is the specific failure that makes a new contributor's first hour their last.
Every entry above names a `file:line`; keep new entries sourced the same way, and record anything
only *plausibly* required in those words rather than as a fact.
