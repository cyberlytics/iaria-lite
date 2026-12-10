%# Copyright (c) 2023-2026 Christoph P. Neumann

% !TeX spellcheck = en-US
% LTeX: language=en-US
% !TeX encoding = utf8
% !TeX program = pdflatex / xelatex / lualatex
% !BIB program = author's choice (classic bibtex, natbib, or biblatex loaded in the document)

% DISCLAIMER: iaria-lite is a thin wrapper around the iaria class.
% It loads iaria in the bibliography-neutral `bibtex` mode, i.e. the class
% neither loads nor configures biblatex/biber. The author chooses the
% bibliography workflow: classic BibTeX, natbib, or a biblatex stack that is
% loaded and configured in the document itself.
%
% The IARIA citation formatting is only a best effort in this mode. If you
% want the opinionated biblatex/biber default that reproduces the IARIA rules
% most faithfully, use the iaria class directly without the `bibtex` option.
%
% All layout, font/engine selection, class options, and anonymous-review
% handling are inherited from iaria; this file intentionally contains no
% formatting code of its own.

\NeedsTeXFormat{LaTeX2e}

\ProvidesClass{iaria-lite}[2026/12/10 IARIA-lite template v0.12.0]

% Forward every document-class option to iaria. iaria in turn forwards the
% IEEEtran options (for example `conference`) to the base class.
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{iaria}}

% The neutral bibliography mode is implied by this wrapper. Accept the option
% explicitly and swallow it so that it is not processed twice.
\DeclareOption{bibtex}{}

\ProcessOptions\relax

\LoadClass[bibtex]{iaria}

\endinput
