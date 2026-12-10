# Requirements — `iaria-lite`

| Field | Value |
| :--- | :--- |
| Document | `REQUIREMENTS.md` |
| Project | `IARIA_template/iaria-lite` |
| Status | Wrapper baseline |
| Last updated | 2026-12-10 |
| Companion document | [ARCHITECTURE.md](ARCHITECTURE.md) |

> This document describes the **problem space**: what the package must achieve and why.
> It deliberately avoids implementation choices, package dependencies, internal macros, and build mechanics.
> Those belong to [ARCHITECTURE.md](ARCHITECTURE.md).

## 1. Purpose

Many IARIA authors do not use the bibliography workflow of the full-featured `iaria` package. They may work with a different engine, a different bibliography processor, or an institutional build pipeline that they cannot change. These authors still need the IARIA page layout and typographic conventions, but they cannot adopt a package that fixes a bibliography stack.

`iaria-lite` exists to provide the IARIA **layout** in a form that leaves the bibliography workflow to the author. It intentionally does **not** implement the IARIA citation style; that is the responsibility of the full-featured package. Its contract is twofold: the page layout must be indistinguishable from the full-featured package, and the class must not impose an engine or a bibliography processor on the author.

## 2. Stakeholders

| Stakeholder | Interest |
| :--- | :--- |
| Authors on non-pdfTeX toolchains | IARIA layout without changing their engine. |
| Authors with an existing bibliography workflow | IARIA layout without adopting a new bibliography processor. |
| IARIA editors and reviewers | Submissions that match the IARIA page layout. |
| Maintainers | A small, portable package that stays aligned with the shared layout layer and does not duplicate it. |
| CTAN users | A clean, installable, well-documented package with examples. |

## 3. Scope

### In scope

- A portable document class for IARIA manuscripts whose layout matches the full-featured IARIA package.
- IARIA page layout and typographic conventions that do not depend on a bibliography workflow.
- Optional author-facing features for subfigures, column balancing, and anonymous-review copies.
- Compatibility with any bibliography workflow the author already uses.
- User documentation, examples, and a CTAN-ready distribution.

### Out of scope

- The IARIA citation and reference style. This package explicitly does not implement it.
- Any requirement that the author use a particular engine, encoding, or bibliography processor.
- Official endorsement by IARIA.
- Editorial quality or scientific content of manuscripts.

## 4. Functional requirements

Priority: **M** = must, **S** = should, **C** = could.

### FR-01 — Portable IARIA document class (M)

The package must provide a reusable document class that produces the IARIA two-column layout.

**Acceptance criteria**

- A new document can be created by selecting the class and supplying the publication-mode option used by the reference examples.
- The class accepts the same documented options as the full-featured IARIA package.
- The class produces a two-column PDF suitable for IARIA submission.
- The layout is indistinguishable from the output of the full-featured package for the same source.
- The class reports its own name, version, and release date in the document log.

### FR-02 — IARIA layout and typography (M)

The class must reproduce the IARIA layout conventions that are independent of citation processing.

**Acceptance criteria**

- Figure references are not abbreviated.
- The paper title uses the IARIA-required size and weight.
- The keyword block is labelled "Keywords" with the IARIA separator and typographic treatment.
- Table captions appear above tables, are centred, use the uppercase table label, and use the IARIA label separator and text style.
- Figure captions appear below figures, are centred, and use the required label separator and text style.
- Subfigure labels use the IARIA-required parenthesised form.
- Text and mathematics use a scalable, Times-compatible typeface with extended glyph coverage and a matching mathematical typeface under every supported engine.
- The typographic identity does not change with the engine, and no element falls back to an unrelated font family.

### FR-03 — Engine portability (M)

The class must compile with each of the major typesetting engines used by IARIA authors.

**Acceptance criteria**

- The shipped examples compile without errors with the engine they are written for, and the example set as a whole exercises every supported engine.
- The class does not require an engine-specific input encoding declaration from the author.
- Engine-specific behaviour is documented rather than hidden.

### FR-04 — Bibliography neutrality (M)

The class must not require, load, or configure a particular bibliography processor or citation package.

**Acceptance criteria**

- A document using the author's own bibliography workflow compiles without class-induced conflicts.
- A document that loads and configures its own bibliography package on top of the class compiles without class-induced conflicts.
- The class does not force a citation style, a reference-list style, or a bibliography backend.
- Removing the author's bibliography setup leaves a compilable document with no citations.

### FR-05 — Explicit non-claim for citation conformance (M)

The package must not present itself as implementing the IARIA citation style.

**Acceptance criteria**

- User-facing documentation states that citation conformance is not provided.
- Documentation directs authors who need citation conformance to the full-featured package.
- No example implies that the package alone produces an IARIA-conforming reference list.

### FR-06 — Subfigure support (S)

Authors must be able to use either of the two common subfigure authoring styles, but not both at once.

**Acceptance criteria**

- Selecting one subfigure style loads the corresponding support and applies the IARIA subfigure formatting.
- Selecting the other style does the same for the other authoring style.
- Selecting both styles is rejected or resolved deterministically without producing a broken document.

### FR-07 — Column balancing on the last page (S)

Authors must be able to request balanced columns at the end of the document.

**Acceptance criteria**

- At least one balancing strategy is available.
- The trade-offs of each strategy (compatibility with automated preprint pipelines, interaction with line-numbering packages, behaviour of footnotes on the last page) are documented for authors.
- The feature is opt-in and does not change documents that do not request it.

### FR-08 — Compatibility with existing author workflows (M)

The class must not gratuitously break common IEEE-style authoring patterns.

**Acceptance criteria**

- Standard IEEE author-block commands used by existing IARIA templates continue to work.
- Unsupported layout modes are ignored with a clear diagnostic rather than silently producing a wrong layout.
- Class options intended for the underlying style are forwarded rather than swallowed.

### FR-09 — Examples and templates (M)

The package must ship working examples that demonstrate correct use.

**Acceptance criteria**

- A minimal working example exists.
- A complete, submission-like example exists.
- An example demonstrates the optional formatting features.
- A dedicated example exists for each supported engine that an author may not want to combine with the portable, engine-guarded preamble.
- The example set demonstrates more than one bibliography workflow, so that authors can see the class is not tied to a particular processor.
- Every shipped example compiles with the engine it targets, and the example set as a whole covers every supported engine.

### FR-10 — User documentation (M)

The package must document installation, class options, examples, engine compatibility, and the citation-style limitation.

**Acceptance criteria**

- The documentation explains how to install the package from the distributed archive.
- The documentation lists every supported class option and its effect.
- The documentation names the supported engines and any engine-specific caveats.
- The documentation states clearly that citation conformance requires the full-featured package.
- The documentation explains the balancing trade-offs and the subfigure choice.

### FR-11 — CTAN-ready distribution (M)

The project must produce an archive that satisfies CTAN packaging expectations.

**Acceptance criteria**

- The archive contains the class source, generated installation files, documentation, license, and examples.
- The archive installs cleanly with the documented installation procedure.
- The archive does not contain build caches or transient compiler output.

### FR-12 — Anonymous review copies (S)

The class should be able to produce a review copy that does not reveal the authors or their institution.

**Acceptance criteria**

- A single option produces an anonymous title block and suppresses identifying metadata; aliases are accepted.
- Thanks footnotes and running headers do not reveal authors in anonymous mode.
- Author-identifying PDF metadata is not emitted in anonymous mode.
- The same source still produces the camera-ready version when the option is omitted.
- Content that cannot be anonymised automatically can be marked for redaction in the source.
- The feature does not change documents that do not request it.
- The feature works under every supported engine.

### FR-13 — Layout equivalence and shared maintenance (M)

The package must present the same IARIA layout as the full-featured IARIA package, and that layout must be maintained in one place rather than duplicated.

**Acceptance criteria**

- For a source that differs only in the class name, the layout of headings, captions, author block, keywords, and page geometry matches the full-featured package.
- A layout correction made to the full-featured package reaches this package without a second manual implementation.
- No layout, font, option, or citation implementation is maintained independently in this package.
- The IARIA citation style remains the responsibility of the full-featured package.

## 5. Non-functional requirements

### NFR-01 — Portability (M)

The class must remain usable across the supported engines and across common TeX Live releases. A change that improves one engine at the cost of another is not acceptable unless the regression is documented and accepted.

### NFR-02 — Reproducibility (M)

The same source, compiled with the same engine and distribution, must produce materially identical output on repeated runs.

### NFR-03 — No hidden toolchain coupling (M)

A dependency that silently requires one engine, one encoding, or one bibliography processor violates the purpose of the package. Such coupling must be absent from the class, not merely undocumented.

### NFR-04 — Usability (M)

A user who follows the shipped example must not need to understand the class internals to obtain a correctly laid-out document.

### NFR-05 — Documentation quality (M)

Documentation must make the package's limits as prominent as its features, so that authors do not mistake layout conformance for citation conformance.

### NFR-06 — Maintainability and consistency (M)

The IARIA layout must be identical to that of the full-featured IARIA package and must be maintained in a single place. Shared behavior with `cs-techrep` must remain consistent where the concern applies. Intentional divergence must be documented in the architecture.

### NFR-07 — Backward compatibility (S)

Author-facing commands and class options that are documented must remain stable across minor releases. Removals or semantic changes require a documented migration note.

### NFR-08 — Licensing (M)

The package must be distributable under the LaTeX Project Public License, version 1.3c or later, with consistent license metadata across source, documentation, and distribution.

### NFR-09 — Distribution hygiene (S)

Build artifacts, editor backups, and transient compiler files must not leak into the CTAN archive or the repository history.

## 6. Constraints

| ID | Constraint |
| :--- | :--- |
| C-01 | The official IARIA formatting guide and editorial rules are authoritative for layout. |
| C-02 | The package must not depend on a specific typesetting engine. It must compile with each documented engine. |
| C-03 | The package must not depend on a specific bibliography processor, citation package, or bibliography backend. |
| C-04 | The package must not claim or imply IARIA citation-style conformance. |
| C-05 | Only the two-column IARIA layout is supported. One-column output is not a supported mode. |
| C-06 | The package is distributed through CTAN and must follow CTAN's metadata, licensing, and archive conventions. |
| C-07 | The package must be maintained in step with its sibling projects; a change to shared layout behavior is incomplete until the siblings are assessed. |
| C-08 | Authors remain responsible for reading the IARIA guides and for achieving citation conformance with a suitable toolchain. |
| C-09 | The package may build on the full-featured IARIA package as an installation prerequisite, provided that authors keep using the `iaria-lite` class name and do not have to rewrite their documents. |
| C-10 | The package may not ship a second copy of a file that the full-featured IARIA package already owns, because that would conflict in a shared TeX installation. |

## 7. Assumptions and open questions

- Authors who need exact IARIA citation formatting will use the full-featured package; the lite package is for bibliography-neutral layout use.
- The full-featured IARIA package is installed alongside this package. This is documented as a prerequisite rather than hidden.
- The supported engine set is the set exercised by the examples. The minimum TeX Live version is an open question and should be stated once decided.
- Anonymous review is supported as an opt-in convenience; the class must not impose it on documents that do not request it.

## 8. Verification approach

| Check | Applies to |
| :--- | :--- |
| Compile every shipped example with the engine it targets, and the engine-neutral examples with every supported engine; confirm zero errors. | FR-03, FR-09, NFR-01, NFR-02 |
| Inspect each log for unresolved references, missing glyphs, and package warnings. | FR-01, NFR-02 |
| Inspect the embedded fonts of the engine-specific outputs and confirm the same Times-compatible text and math families. | FR-02, FR-03 |
| Compile a document with an author-supplied bibliography workflow, with a document-loaded bibliography package, and without any bibliography setup. | FR-04 |
| Compare the layout of the same source compiled with this package and with the full-featured package. | FR-01, FR-13 |
| Compile the same source in anonymous and normal mode with every supported engine and diff the identifying content. | FR-12 |
| Search the class source for forbidden coupling (engine-specific encoding, bibliography packages). | NFR-03, C-02, C-03 |
| Compare a reference document against the IARIA layout checklist. | FR-02 |
| Review documentation for the citation-style limitation. | FR-05, FR-10, NFR-05 |
| Build the distribution archive and install it into a clean TeX tree. | FR-11, NFR-08, NFR-09 |

## 9. Traceability

| Requirement group | Architecture section |
| :--- | :--- |
| FR-01, FR-08 | Class component; class options and pass-through |
| FR-02 | Shared layout layer; caption and float subsystem; font selection |
| FR-03, FR-04, FR-05 | Wrapper architecture; inherited engine support; bibliography neutrality |
| FR-06, FR-07 | Optional feature loading (inherited) |
| FR-13 | Wrapper architecture; single-source layout decision |
| FR-09 | Examples component |
| FR-10 | Documentation component |
| FR-11, NFR-08, NFR-09 | Build and release pipeline; distribution layout |
| FR-12 | Anonymous-review block |
| NFR-06 | Cross-package synchronization |
