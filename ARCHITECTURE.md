# Architecture — `iaria-lite`

| Field | Value |
| :--- | :--- |
| Document | `ARCHITECTURE.md` |
| Project | `IARIA_template/iaria-lite` |
| Status | Initial baseline |
| Last updated | 2026-12-08 |
| Companion document | [REQUIREMENTS.md](REQUIREMENTS.md) |

> This document describes the **solution space**: how the package is built and why.
> Requirements and publisher rules live in [REQUIREMENTS.md](REQUIREMENTS.md).

## 1. System context

`iaria-lite` is the portable subset of the IARIA layout layer. It inherits from `IEEEtran`, applies the IARIA typographic deviations, offers the same optional subfigure and balancing features, and deliberately omits every dependency that would pin an engine or a bibliography workflow.

```text
                         +-----------------------------------+
                         |            IARIA layout rules     |
                         +-----------------+-----------------+
                                           | constrains
                                           v
  Author  ----- writes ----->  +-------------------------+  ---- compiles ---->  PDF
                               | iaria-lite class        |
                               | + examples + docs       |
                               +-----+-------------+-----+
                                     |             |
                        builds on    |             |  packaged as
                                     v             v
                              +-------------+  +-----------+
                              |  IEEEtran   |  |   CTAN    |
                              +-------------+  +-----------+

  Engine:        author's choice (pdfTeX, XeTeX, LuaTeX)
  Bibliography:  author's choice (any workflow; the class is agnostic)
```

### External actors and systems

| Actor / system | Relationship |
| :--- | :--- |
| Author | Provides manuscript source, engine choice, and bibliography workflow. |
| IARIA | Publishes the authoritative formatting and editorial rules. |
| IEEEtran | Supplies the base class, author block, and IEEE layout defaults. |
| TeX distribution | Supplies the selected engine, fonts, and third-party packages. |
| Author's bibliography processor | External to the class; never configured or required by it. |
| CTAN | Distributes the packaged archive. |

## 2. Repository layout

```text
iaria-lite/
├── src/iaria-lite.cls                    # the class (single source of truth)
├── doc/iaria-lite.tex                    # user documentation source (ltxdoc)
├── static/                               # copied verbatim into the CTAN archive
│   ├── README
│   ├── docstrip.cfg
│   └── iaria-lite-example-ctan.zip       # shipped example bundle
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
| `src/iaria-lite.cls` | Class implementation: option handling, base class, layout overrides, optional features. No bibliography configuration. |
| `doc/iaria-lite.tex` | Human documentation in `ltxdoc` form; converted to `.dtx` by the build. |
| `static/` | Files that must appear unchanged in the CTAN archive. |
| `patch/msg.txt` | Post-processing message inserted into the generated installation file. |
| `dependencies/` | Vendored `makedtx`. |
| `examples/` | Executable specification of supported usage; each directory carries a copy of the class. |
| `Makefile` | Canonical build interface. |
| `_cpn_*.cmd` | Windows convenience wrappers. |

## 3. Components

### 3.1 Class component (`src/iaria-lite.cls`)

| Block | Responsibility |
| :--- | :--- |
| Option markers | Global counters record `subfig`, `subcaption`, `pbalance`, `flushend`, `double-blind`. |
| Option declarations | Declares package-specific options, ignores `onecolumn`, forwards unknown options to `IEEEtran`. |
| Base class | Loads `IEEEtran`; the author supplies the required `conference` option. |
| Fonts | Times-like text font. No input-encoding declaration and no forced output encoding. |
| Graphics and links | `graphicx`, `xcolor`, `url`, `orcidlink`, `hyperref` with hidden links and Unicode. |
| IEEE deviations | Title size, keyword label and separator, keyword italics, figure-reference wording, author-block sizing, caption separator patch. |
| Captions and floats | `caption` + `floatrow` configuration for table captions above and figure captions below. |
| Optional features | Conditionally loads `subfig` or `subcaption`, and `pbalance` or `flushend`. |
| Anonymous review | Replaces the author block, suppresses thanks and running headers, strips PDF metadata, and defines `\anonymize`. |
| Final utilities | `extdash` for breakable hyphenated words. |

There is **no** bibliography block. This is the defining architectural difference from `iaria`.

### 3.2 Deliberate omissions

| Omitted concern | Why |
| :--- | :--- |
| Input encoding declaration | Would force pdfTeX-style source handling and break the portability contract. |
| Forced output encoding | Same reason. |
| Bibliography package | Would force a processor and a citation model. |
| Bibliography configuration | Would implement a citation style the package explicitly does not claim. |

These omissions are requirements, not accidents. See REQUIREMENTS FR-04, FR-05, C-02, and C-03.

### 3.3 Documentation component (`doc/iaria-lite.tex`)

Authored as `ltxdoc`, converted into `iaria-lite.dtx` by `makedtx`, and typeset to `iaria-lite.pdf`.

### 3.4 Examples component (`examples/`)

| Example | Purpose |
| :--- | :--- |
| `iaria-lite-example-ctan` | Submission-like example shipped to CTAN. |
| `iaria-lite-example-doubleblind` | Demonstrates anonymous review with the `double-blind` option. |
| `iaria-lite-example-imrad` | Fast acceptance check for the common IMRAD structure using classic BibTeX. |
| `iaria-lite-example-formatting` | Exercises formatting features and the balancing option. |

Each example carries its own copy of `iaria-lite.cls`. The canonical class lives in `src/`; examples are synchronized with `src/_cpn_copyIntoExamplesFolder_cls.cmd` (or the equivalent wrapper at the project root). Never edit an example copy as the source of truth.

> Note: the workspace-level `AGENTS.md` names `examples/iaria-lite-example-imrad/` as a fast acceptance target. That directory now exists and is verified under all three engines.

### 3.5 Packaging component

`Makefile`, `static/`, `patch/`, and `dependencies/` together turn source into a CTAN archive.

## 4. Dependency inventory

| Layer | Package | Role |
| :--- | :--- | :--- |
| Base class | `IEEEtran` | Layout, author block, IEEE defaults, option plumbing. |
| Typography | `times` | Times-like text font required by the IARIA look. |
| Graphics | `graphicx` | Figure inclusion. |
| Colour | `xcolor` | Colour support. |
| Links | `url` | URL typesetting. |
| Links | `hyperref` | PDF links and metadata. |
| Identity | `orcidlink` | ORCID icons in author metadata. |
| Patching | `xpatch` | Patch IEEEtran's keyword separator. |
| Patching | `etoolbox` | Patch the caption separator (loaded via `\usepackage` inside the class; `\RequirePackage` would be stylistically preferable). |
| Captions | `caption` | Caption look and feel. |
| Floats | `floatrow` | Caption placement (table above, figure below). |
| Optional | `subfig` | Subfigure authoring style A. |
| Optional | `subcaption` | Subfigure authoring style B. |
| Optional | `pbalance` | Column balancing; not compatible with the arXiv automated process. |
| Optional | `flushend` | Column balancing; arXiv-compatible, but conflicts with `lineno`. |
| Hyphenation | `extdash` | Breakable dashes via `\-/`. |

### 4.1 Explicitly absent

The following must not appear as dependencies of the class:

| Forbidden dependency | Reason |
| :--- | :--- |
| `inputenc` | Pins the document to a pdfTeX-style input encoding. |
| `fontenc` (forced) | Pins output encoding and can conflict with fontspec-based engines. |
| `biblatex` | Pins a bibliography processor and a citation model. |
| `biber` | Same reason. |
| `natbib` / `bibtex` (loaded by the class) | Would still be a forced citation model. Authors may use them; the class must not. |

Enforcement is by review plus the search command in section 10.

## 5. Interfaces

### 5.1 Class options

| Option | Effect |
| :--- | :--- |
| `conference` | Passed to `IEEEtran`; required by IARIA and by the examples. Suppresses page numbers. |
| `a4paper` | Passed to `IEEEtran`. |
| `subfig` | Loads `subfig` with `caption=false,font=footnotesize`; use `\subfloat`. |
| `subcaption` | Loads `subcaption`; subfigure labels become parenthesised and footnotesize; use `\subfigure`. |
| `pbalance` | Loads `pbalance`; incompatible with the arXiv automated process. |
| `flushend` | Loads `flushend`; arXiv-compatible but conflicts with `lineno`. |
| `double-blind`, `doubleblind`, `anonymous` | Replace the author block, suppress thanks and running headers, strip PDF metadata, and define `\anonymize`. |
| `onecolumn` | Ignored with `\OptionNotUsed`. |
| anything else | Forwarded to `IEEEtran` via `\PassOptionsToClass`. |

### 5.2 Author-facing commands

| Command | Interface |
| :--- | :--- |
| `\title{...}` | Redefined to apply the IARIA title size and weight. |
| `\author{...}` | IEEEtran author block; use `\IEEEauthorblockN` and `\IEEEauthorblockA` inside. |
| `\IEEEauthorblockN{...}` | Author names; redefined to `\large`. |
| `\IEEEauthorblockA{...}` | Affiliation block; IEEEtran semantics. |
| `\IEEEkeywords{...}` | Keyword block; label and typography adjusted by the class. |
| `\orcidlink{...}` | ORCID icon; provided by `orcidlink`. |
| Author's citation commands | Defined entirely outside the class. |

### 5.3 Private interface

Option markers are internal counters (`iaria@*tracker`) and may change without notice.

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
    └── template/            # extracted iaria-lite-example-ctan.zip
```

## 7. Key decisions

### ADR-001 — Implement the portable subset of the IARIA layout layer

**Decision.** Share the `IEEEtran` base, the IARIA typographic deviations, the caption/float configuration, the optional feature set, and the anonymous-review layer with `iaria`, but omit the bibliography layer.

**Rationale.** Layout is engine-independent; citation formatting is not. Separating the two gives authors a portable path without pretending the portability comes for free.

**Consequence.** `iaria` and `iaria-lite` contain duplicated layout code. Synchronization is manual; see section 8.

### ADR-002 — No bibliography dependency at all

**Decision.** Do not load or configure any bibliography package, and do not provide a citation style.

**Rationale.** Any bibliography package choice is a workflow choice. Loading one would violate the portability contract even if the author could override it later.

**Consequence.** Authors bring their own citation setup. The package cannot and does not claim IARIA citation conformance. Documentation must say so prominently.

### ADR-003 — Do not declare input or output encoding

**Decision.** Omit input-encoding and output-encoding declarations from the class.

**Rationale.** Encoding declarations are engine-specific. Leaving them to the author is the only way to remain neutral across the supported engines.

**Consequence.** Authors on pdfTeX must declare UTF-8 handling themselves if their document needs it. This is a documented author responsibility, not a class feature.

### ADR-004 — Load optional features through marker counters

**Decision.** Record requested features in global counters, process options, then conditionally require the corresponding packages after the base configuration.

**Rationale.** `subfig` and `subcaption` must be loaded late and only when requested; the balancing strategy is author-controlled.

**Consequence.** Option handling is split into declaration and loading phases. Internal counters are private.

### ADR-005 — Keep the same caption/float layer as `iaria`

**Decision.** Apply identical `caption` + `floatrow` configuration to table and figure captions.

**Rationale.** Caption behavior is part of the IARIA layout contract and does not depend on citation processing. Keeping it identical prevents drift between the two IARIA packages.

**Consequence.** Any change to caption behavior must be made in both packages in the same change cycle.

### ADR-006 — Examples carry a copy of the class

**Decision.** Every example directory contains `iaria-lite.cls`.

**Rationale.** Examples must compile standalone, including when extracted from the CTAN archive.

**Consequence.** Class edits must be propagated to every example. The copy script and acceptance build are the guard.

### ADR-007 - Anonymous review is part of the portable layout layer

**Decision.** Implement the `double-blind` option (aliases `doubleblind`, `anonymous`) and `\anonymize` exactly as in `iaria`.

**Rationale.** Anonymous review is a presentation concern that depends only on the `IEEEtran` base and package loading order, not on the bibliography stack. Keeping the interface identical lets authors move a manuscript between the two IARIA packages without rewriting it.

**Consequence.** The anonymous-review block is duplicated in both classes and must be synchronized like the rest of the shared layout layer. The feature is engine-neutral, so it must pass the full multi-engine compile matrix.

## 8. Cross-package synchronization

| Concern | `iaria` | `iaria-lite` | `cs-techrep` |
| :--- | :--- | :--- | :--- |
| Base class | `IEEEtran` | `IEEEtran` | `IEEEtran` |
| IARIA layout deviations | Yes | Yes | Partly (shared caption/float patterns) |
| IARIA citation style | Yes | No | No |
| Bibliography backend | Fixed `biblatex`/biber | Author's choice | `biblatex`/biber |
| Caption/float configuration | Yes | Yes | Yes |
| Optional subfigure/balancing | Yes | Yes | Yes |
| Anonymous review | Yes | Yes | Yes |
| Metadata variable layer | No | No | Yes |
| License/citation footer | No | No | Yes |

**Shared-change rule.** A change to option parsing, base-class interaction, caption/float configuration, subfigure handling, or balancing support must be evaluated in all three packages. For `iaria-lite`, every such change also requires the multi-engine compile matrix.

## 9. Known gaps and risks

| Item | Detail | Impact |
| :--- | :--- | :--- |
| Engine testing is manual | There is no automated multi-engine matrix. | A change can break one engine unnoticed. The manual matrix in section 10 is the current guard. |
| Example drift | Examples hold copies of the class. | A forgotten copy step ships stale examples. The root copy script now works and is the guard. |

### Resolved

| Item | Resolution |
| :--- | :--- |
| No anonymous review | `double-blind` (aliases `doubleblind`, `anonymous`) and `\anonymize` now match the sibling packages. |
| Contradictory packaging README | `static/README` now describes the package as a convenient environment and consistently states that it does not implement the IARIA citation style. |
| Missing IMRAD example | Added `examples/iaria-lite-example-imrad/`, verified with pdfLaTeX, XeLaTeX, and LuaLaTeX using BibTeX. |
| `\usepackage{etoolbox}` inside the class | Now loaded with `\RequirePackage`. |
| Stale class comment | The header now refers to `\documentclass[conference]{iaria-lite}` and the `iaria-lite` class. |
| Copyright start year in generated `.dtx` | The Makefile now passes `-date "2023-..."`, matching the sibling packages. |
| Corrupt root copy script | Replaced with the working `src/` script. |

## 10. Verification

Minimum acceptance sequence for a class change:

```powershell
# 1. Guardrail: no engine or bibliography coupling in the class.
Select-String -Path src\*.cls -Pattern 'inputenc|fontenc|biblatex|biber|natbib|bibtex'

# 2. Build the package artifacts and archive.
make compile
make dist

# 3. Multi-engine compile of the fast example (classic BibTeX).
cd examples/iaria-lite-example-imrad
pdflatex -interaction=nonstopmode -halt-on-error iaria-lite-example-imrad.tex
bibtex iaria-lite-example-imrad
pdflatex -interaction=nonstopmode -halt-on-error iaria-lite-example-imrad.tex
pdflatex -interaction=nonstopmode -halt-on-error iaria-lite-example-imrad.tex

xelatex -interaction=nonstopmode -halt-on-error iaria-lite-example-imrad.tex
bibtex iaria-lite-example-imrad
xelatex -interaction=nonstopmode -halt-on-error iaria-lite-example-imrad.tex
xelatex -interaction=nonstopmode -halt-on-error iaria-lite-example-imrad.tex

lualatex -interaction=nonstopmode -halt-on-error iaria-lite-example-imrad.tex
bibtex iaria-lite-example-imrad
lualatex -interaction=nonstopmode -halt-on-error iaria-lite-example-imrad.tex
lualatex -interaction=nonstopmode -halt-on-error iaria-lite-example-imrad.tex
```

The example uses classic BibTeX; substitute the author's bibliography processor for other stacks. The class must not be the reason that step is required.

Inspect each `.log` for unresolved references, missing glyphs, and package warnings. Compile `iaria-lite-example-formatting` as well when the changed area touches captions, subfigures, or balancing.
