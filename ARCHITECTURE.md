# Architecture — `iaria-lite`

| Field | Value |
| :--- | :--- |
| Document | `ARCHITECTURE.md` |
| Project | `IARIA_template/iaria-lite` |
| Status | Wrapper architecture |
| Last updated | 2026-12-10 |
| Companion document | [REQUIREMENTS.md](REQUIREMENTS.md) |

> This document describes the **solution space**: how the package is built and why.
> Requirements and publisher rules live in [REQUIREMENTS.md](REQUIREMENTS.md).

## 1. System context

`iaria-lite` is a **thin wrapper around the `iaria` class**. It contains no layout,
font, option, or bibliography code of its own. Every call to
`\documentclass{iaria-lite}` loads `iaria` in its `bibtex` mode:

```latex
\ProvidesClass{iaria-lite}[...]
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{iaria}}
\DeclareOption{bibtex}{}
\ProcessOptions\relax
\LoadClass[bibtex]{iaria}
```

The wrapper exists for two reasons:

1. **Compatibility.** Existing `iaria-lite` documents keep their class name and
   their bibliography-neutral behaviour.
2. **Single source of truth.** The IARIA layout is implemented exactly once, in
   `iaria`. A layout fix reaches both packages without a manual copy step.

`bibtex` mode is what makes the wrapper bibliography-neutral: `iaria` then loads
neither `biblatex` nor `biber` and installs only guarded fallback stubs for the
biblatex-only commands. A document may still load and configure `biblatex`
itself; the stubs disappear via `\@ifpackageloaded{biblatex}`.

```text
                         +-----------------------------------+
                         |            IARIA layout rules     |
                         +-----------------+-----------------+
                                           | constrains
                                           v
  Author  ----- writes ----->  +-------------------------+  ---- compiles ---->  PDF
                               | iaria-lite.cls (wrapper) |                       |
                               | + examples + docs       |                       |
                               +------------+------------+                       |
                                            | \LoadClass[bibtex]                  |
                                            v                                     |
                               +-------------------------+                        |
                               | iaria.cls (full class)  |---- builds on ----> IEEEtran
                               +-------------------------+

  Engine:        author's choice (pdfTeX, XeTeX, LuaTeX), inherited from iaria
  Bibliography:  author's choice; the wrapper forces iaria's `bibtex` mode and
                 leaves the bibliography stack to the document
```

### External actors and systems

| Actor / system | Relationship |
| :--- | :--- |
| Author | Provides manuscript source, engine choice, and bibliography workflow. |
| IARIA | Publishes the authoritative formatting and editorial rules. |
| `iaria` package | Supplies the complete IARIA layout, fonts, options, and anonymous-review layer. |
| IEEEtran | Supplies the base class via `iaria`. |
| TeX distribution | Supplies the selected engine, fonts, and third-party packages. |
| Author's bibliography processor | External to both classes; selected by the document. |
| CTAN | Distributes the `iaria-lite` archive; the `iaria` dependency is resolved from the installed `iaria` package. |

## 2. Repository layout

```text
iaria-lite/
├── src/iaria-lite.cls                    # the wrapper (single source of truth)
├── doc/iaria-lite.tex                    # user documentation source (ltxdoc)
├── static/                               # copied verbatim into the CTAN archive
│   ├── README
│   ├── docstrip.cfg
│   └── iaria-lite-example-ctan.zip       # shipped example bundle (no *.cls)
├── patch/msg.txt                         # appended to the generated .ins file
├── dependencies/makedtx-1_2.zip          # build tool, vendored
├── examples/                             # development and acceptance examples
├── tools/                                # local helper scripts
├── Makefile                              # compile / dist / clean pipeline
├── dist/iaria-lite.zip                   # release artifact (generated)
└── build/                                # intermediate artifacts (generated)
```

| Path | Responsibility |
| :--- | :--- |
| `src/iaria-lite.cls` | Wrapper: option forwarding, `bibtex` swallow, `\LoadClass[bibtex]{iaria}`. No formatting code. |
| `doc/iaria-lite.tex` | Human documentation in `ltxdoc` form; converted to `.dtx` by the build. |
| `static/` | Files that must appear unchanged in the CTAN archive. |
| `patch/msg.txt` | Post-processing message inserted into the generated installation file. |
| `dependencies/` | Vendored `makedtx`. |
| `examples/` | Executable specification of supported usage; each directory carries `iaria-lite.cls` and `iaria.cls`. |
| `Makefile` | Canonical build interface. |
| `_cpn_*.cmd` | Windows convenience wrappers. |

## 3. Components

### 3.1 Wrapper component (`src/iaria-lite.cls`)

| Block | Responsibility |
| :--- | :--- |
| Identity | `\NeedsTeXFormat`, `\ProvidesClass{iaria-lite}[<date> ...]`. |
| Option forwarding | `\DeclareOption*{\PassOptionsToClass{\CurrentOption}{iaria}}` forwards everything, including IEEEtran options such as `conference`. |
| Mode pinning | `\DeclareOption{bibtex}{}` swallows the option so it is not processed twice. |
| Class load | `\LoadClass[bibtex]{iaria}` — the only functional line. |

There is **no** layout, font, caption, subfigure, balancing, or anonymous-review
code in this package. Those concerns live exclusively in `iaria`.

### 3.2 Inherited layout (from `iaria`)

All of the following are inherited, not reimplemented:

- IEEEtran base class and IARIA typographic deviations.
- Engine-dependent font selection (`iftex` branch).
- Caption and float configuration.
- Optional subfigure (`subfig` / `subcaption`) and balancing (`pbalance` / `flushend`) support.
- Anonymous-review support (`double-blind` and aliases, `\anonymize`).
- The guarded bibliography stubs for `bibtex` mode.

### 3.3 Documentation component (`doc/iaria-lite.tex`)

Authored as `ltxdoc`, converted into `iaria-lite.dtx` by `makedtx`, and typeset to
`iaria-lite.pdf`. It documents the wrapper contract, the `iaria` dependency, and
the three supported bibliography scenarios (classic BibTeX, natbib, and
document-loaded biblatex).

### 3.4 Examples component (`examples/`)

| Example | Purpose |
| :--- | :--- |
| `iaria-lite-example-ctan` | Submission-like example shipped to CTAN; loads biblatex itself. |
| `iaria-lite-example-doubleblind` | Anonymous review with the `double-blind` option. |
| `iaria-lite-example-formatting` | Formatting features and the balancing option. |
| `iaria-lite-example-pdftex-imrad-bibtex` | pdfLaTeX + classic BibTeX. |
| `iaria-lite-example-xetex-imrad-bibtex` | XeLaTeX + BibTeX. |
| `iaria-lite-example-luatex-imrad-bibtex` | LuaLaTeX + BibTeX. |
| `iaria-lite-example-pdftex-imrad-biblatexbiber` | pdfLaTeX + document-loaded biblatex/biber. |
| `iaria-lite-example-xetex-imrad-biblatexbiber` | XeLaTeX + document-loaded biblatex/biber. |
| `iaria-lite-example-luatex-imrad-biblatexbiber` | LuaLaTeX + document-loaded biblatex/biber. |

Each example carries **both** `iaria-lite.cls` and `iaria.cls`, so it compiles
standalone without a pre-installed package. The canonical classes live in
`src/`; examples are synchronized with
`src/_cpn_copyIntoExamplesFolder_cls.cmd`, which copies both files.

The `-biblatexbiber` projects prove the neutrality contract: they load and
configure `biblatex` in the document on top of the wrapper's `bibtex` mode.

### 3.5 Packaging component

`Makefile`, `static/`, `patch/`, and `dependencies/` together turn source into a
CTAN archive.

The **archive intentionally contains only `iaria-lite.cls`**, not `iaria.cls`.
Bundling `iaria.cls` would ship a second copy of a file owned by the `iaria`
package and cause a file conflict in TeX Live. The `iaria` dependency is declared
in the documentation and resolved by the installed `iaria` package.

## 4. Dependency inventory

| Layer | Package | Role |
| :--- | :--- | :--- |
| Required class | `iaria` (≥ 0.13.0) | Provides the complete layout; loaded in `bibtex` mode. |
| Base class (transitive) | `IEEEtran` | Supplied through `iaria`. |
| Typography (transitive) | `tgtermes`, `newtxmath` (pdfTeX); `fontspec`, `unicode-math` (XeTeX/LuaTeX) | Supplied through `iaria`. |
| Captions/floats (transitive) | `caption`, `floatrow`, `etoolbox`, `xpatch` | Supplied through `iaria`. |
| Links/graphics (transitive) | `graphicx`, `xcolor`, `url`, `hyperref`, `orcidlink` | Supplied through `iaria`. |
| Optional (transitive) | `subfig`, `subcaption`, `pbalance`, `flushend`, `extdash`, `silence`, `iftex` | Supplied through `iaria`. |

The wrapper itself imports nothing beyond `iaria`.

### 4.1 Explicitly absent from the wrapper

| Forbidden content | Reason |
| :--- | :--- |
| Layout / font / caption code | Duplicates `iaria` and breaks the single-source rule. |
| `inputenc` / `fontenc` | Would pin an engine and contradict the inherited `iftex` design. |
| `biblatex` / `biber` / `natbib` loading | The wrapper must stay bibliography-neutral. |
| `iaria.cls` in the CTAN archive | Duplicate file ownership; CTAN/TeX Live conflict. |

## 5. Interfaces

### 5.1 Class options

The wrapper defines exactly one option of its own and forwards everything else.

| Option | Effect |
| :--- | :--- |
| `bibtex` | Accepted and swallowed; `bibtex` mode is already forced by `\LoadClass`. |
| anything else | Forwarded to `iaria` via `\PassOptionsToClass`; `iaria` forwards IEEEtran options onward. |

Because `iaria` receives every option, the `iaria` options (`conference`,
`a4paper`, `subfig`, `subcaption`, `pbalance`, `flushend`, `double-blind`, and the
aliases) remain available unchanged. See the `iaria` documentation for their
effects.

### 5.2 Author-facing commands

All author-facing commands are inherited from `iaria`: `\title`, `\author`,
`\IEEEauthorblockN`, `\IEEEauthorblockA`, `\IEEEkeywords`, `\orcidlink`,
`\anonymize`, `\ifdoubleblind`. Citation commands are defined entirely by the
document's own bibliography stack.

### 5.3 Private interface

The wrapper has no private interface. Internal `iaria@*` markers belong to
`iaria` and may change without notice.

## 6. Build and release pipeline

```text
src/iaria-lite.cls ─┐
doc/iaria-lite.tex ─┼─> makedtx ─> build/obj/iaria-lite.dtx
LICENSE ────────────┘              build/obj/iaria-lite.ins  (patched with patch/msg.txt)
                                           │
                                           v
                                     latexmk (pdf)
                                           │
                                           v
                                    build/doc/iaria-lite.pdf

static/* ──> build/dist/iaria-lite/  (README, docstrip.cfg)
                    │
                    ├─ unzip iaria-lite-example-ctan.zip -> template/
                    ├─ add iaria-lite.ins, iaria-lite.dtx, iaria-lite.pdf
                    └─ zip -> dist/iaria-lite.zip
```

### 6.1 Commands

| Command | Result |
| :--- | :--- |
| `make` / `make compile` | Builds `.ins`, `.dtx`, and the documentation PDF. |
| `make dist` | Builds the CTAN archive `dist/iaria-lite.zip`. |
| `make clean` | Removes `build/` and `dist/`. |

### 6.2 Toolchain

- GNU make, a TeX distribution with `latexmk`, Perl, and standard Unix text/file utilities.
- `makedtx` is unpacked from the vendored archive into `build/tools/`.
- The Makefile invokes `texliveonfly --compiler=latexmk --arguments='-shell-escape -pdf'`.
- The CTAN build can be reproduced in the `cyberlytics/ctan-prep:latest` Docker image.

### 6.3 CTAN archive layout

```text
iaria-lite.zip
└── iaria-lite/
    ├── README
    ├── COPYING
    ├── docstrip.cfg
    ├── iaria-lite.ins
    ├── iaria-lite.dtx
    ├── iaria-lite.pdf
    └── template/            # extracted iaria-lite-example-ctan.zip (no *.cls)
```

## 7. Key decisions

### ADR-001 — Implement `iaria-lite` as a thin wrapper

**Decision.** Replace the duplicated class implementation with
`\LoadClass[bibtex]{iaria}` and option forwarding. Remove all layout code from
`iaria-lite`.

**Rationale.** The layout layer was duplicated between `iaria` and `iaria-lite`.
Every fix had to be applied twice, and the copies drifted. A wrapper makes
`iaria` the single source of truth while preserving the public class name.

**Consequence.** `iaria-lite` now depends on an installed `iaria`. A layout
change in `iaria` reaches both packages immediately; `iaria-lite` must never be
patched independently.

### ADR-002 — Pin `bibtex` mode to preserve bibliography neutrality

**Decision.** `\LoadClass[bibtex]{iaria}` so the wrapper never loads or configures
`biblatex`/`biber`.

**Rationale.** Existing `iaria-lite` users chose the package to keep their own
bibliography workflow. Loading `iaria`'s default biblatex stack would have been a
backward-incompatible change.

**Consequence.** `iaria`'s `bibtex`-mode stubs must not predefine biblatex
commands. They are installed at `\begin{document}` and only when `biblatex` has
not been loaded, so a document can still load and configure it.

### ADR-003 — Do not ship `iaria.cls` in the `iaria-lite` archive

**Decision.** The CTAN archive contains only `iaria-lite.cls`; the `iaria`
dependency is documented and resolved from the installed package.

**Rationale.** A second `iaria.cls` would conflict with the `iaria` package in
TeX Live and split ownership of the same file.

**Consequence.** First-time users must install `iaria` as well. Examples still
carry both classes so they compile standalone in the source repository.

### ADR-004 — Examples carry both class files

**Decision.** Every `examples/*` directory contains `iaria-lite.cls` and
`iaria.cls`.

**Rationale.** Examples must compile without a pre-installed package, including
when copied out of the repository.

**Consequence.** The copy script must refresh both files; it is the guard against
stale examples.

### ADR-005 — Inherit anonymous review and optional features

**Decision.** Do not override the `double-blind`, `subfig`, `subcaption`,
`pbalance`, or `flushend` handling. Inherit it from `iaria`.

**Rationale.** These are presentation concerns independent of the bibliography
stack, and keeping one implementation guarantees identical behaviour in both
packages.

**Consequence.** Their tests are the `iaria` tests plus the `iaria-lite` wrapper
compile matrix. The `doubleblind` and `formatting` examples exercise them through
the wrapper.

## 8. Cross-package synchronization

| Concern | `iaria` | `iaria-lite` | `cs-techrep` |
| :--- | :--- | :--- | :--- |
| Base class | `IEEEtran` | `IEEEtran` (via `iaria`) | `IEEEtran` |
| IARIA layout deviations | Yes | Inherited | Partly (shared caption/float patterns) |
| IARIA citation style | Yes | No (author's choice) | No |
| Bibliography backend | Fixed `biblatex`/biber; opt-in `bibtex` | `bibtex` mode forced by wrapper; author supplies the stack | `biblatex`/biber; opt-in `bibtex` |
| Caption/float configuration | Yes | Inherited | Yes |
| Optional subfigure/balancing | Yes | Inherited | Yes |
| Anonymous review | Yes | Inherited | Yes |
| Metadata variable layer | No | No | Yes |
| License/citation footer | No | No | Yes |

**Shared-change rule.** A change to option parsing, base-class interaction,
caption/float configuration, subfigure handling, balancing support, or the
anonymous-review layer belongs in `iaria` and is inherited by `iaria-lite`
automatically. After changing `iaria.cls`, refresh the `iaria-lite` examples so
they carry the new class. `cs-techrep` must still be evaluated separately.

## 9. Known gaps and risks

| Item | Detail | Impact |
| :--- | :--- | :--- |
| Installed `iaria` required | The archive does not bundle `iaria.cls`. | A user who installs only `iaria-lite` gets a "class not found" error. Documentation must state the dependency prominently. |
| Example drift | Examples hold copies of both classes. | A forgotten copy step ships a stale class. The copy scripts are the guard. |
| Engine testing is manual | There is no automated multi-engine matrix. | A change can break one engine unnoticed. The manual matrix in section 10 is the current guard. |
| Wrapper adds a class-load indirection | Errors are reported against `iaria`. | Diagnostics name `iaria`; documentation explains the relationship. |

### Resolved

| Item | Resolution |
| :--- | :--- |
| Duplicated layout code | Replaced by the wrapper; `iaria` is the single source of truth. |
| Bibliography-mode lock-in | The wrapper forces `bibtex` mode, and `iaria`'s stubs are guarded so document-loaded biblatex still works. |
| CTAN file conflict | The archive intentionally excludes `iaria.cls`. |
| Stale example class copies | The copy scripts refresh both `iaria-lite.cls` and `iaria.cls`. |

## 10. Verification

Minimum acceptance sequence for a wrapper or `iaria` change:

```powershell
# 1. Guardrail: the wrapper must contain no formatting or bibliography code.
Select-String -Path src\iaria-lite.cls -Pattern 'inputenc|fontenc|biblatex|biber|natbib|IEEEtran|caption|floatrow'

# 2. Refresh the examples so they carry the current wrapper and class.
cd src
.\_cpn_copyIntoExamplesFolder_cls.cmd

# 3. Build the package artifacts and archive.
cd ..
make compile
make dist

# 4. Multi-engine compile of the classic-BibTeX acceptance example.
cd examples\iaria-lite-example-pdftex-imrad-bibtex
pdflatex -interaction=nonstopmode -halt-on-error *.tex
bibtex iaria-lite-example-pdftex-imrad-bibtex
pdflatex -interaction=nonstopmode -halt-on-error *.tex
pdflatex -interaction=nonstopmode -halt-on-error *.tex
```

Repeat step 4 with the `-xetex-` and `-luatex-` `-bibtex` examples using their
engine. Then compile the `-biblatexbiber` examples with their engine, `biber`,
and two further engine runs; they must stay green, because they prove that the
document can load `biblatex` on top of the wrapper's `bibtex` mode.

Inspect each `.log` for unresolved references, missing glyphs, and package
warnings. Compile `iaria-lite-example-formatting` and
`iaria-lite-example-doubleblind` as well when the changed area touches captions,
subfigures, balancing, or anonymous review.
