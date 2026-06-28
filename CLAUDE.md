# CLAUDE.md — Local LaTeX authoring with an AI agent

Conventions for an AI coding agent (Claude Code, or any LLM with shell access)
writing and compiling LaTeX in this repository. The aim: author documents locally
with no cloud editor, no compile timeout, and full-resolution figures.

## How to build

- **One command:** `./build.sh` — compiles `src/main.tex` with Tectonic and writes
  the reading copy to `output/`.
- **First run** downloads the TeX package bundle (cached afterwards), so it may take
  a minute; later builds are fast.
- **After every change, run `./build.sh` and confirm it ends with 0 errors** before
  treating the edit as done. Don't assume the compile worked — verify it.
- There is **no compile-time budget** locally, so use full-resolution images and
  long documents freely.

## Engine: Tectonic = XeTeX (read this — it bites)

Tectonic drives the XeTeX engine. The most common silent failure:

- **Use ASCII quotation marks, never literal "smart"/curly quotes.** Write
  `` `single' `` and `` ``double'' `` — *not* the Unicode characters
  U+2018/2019/201C/201D. XeTeX with the default fonts can **drop them silently** (the
  text simply vanishes, with no error). If you paste prose from a word processor,
  convert curly quotes to ASCII first.
- **Dashes:** `--` for an en-dash (ranges, e.g. `2010--2014`), `---` for an em-dash.
  Pick one style — spaced ` --- ` or closed `---` — and keep it consistent
  document-wide.
- **Accented characters are fine** (`caf\'e`, `na\"ive`, or literal `é`/`ä`) — XeTeX
  reads UTF-8 natively. It is only the curly *quotes* that are the trap.

## Structure & conventions

- Source lives in `src/` (entry point `src/main.tex`). For multi-file projects, keep
  `main.tex` as the root and `\input`/`\include` the rest.
- `output/` holds the compiled PDF; `.tools/` holds the Tectonic binary. Both are
  gitignored — never commit them.
- **Bibliography:** Tectonic runs biber/bibtex automatically — no manual passes
  needed. If a `\bibliography{...}` setup misbehaves, a hand-numbered
  `\begin{thebibliography}` with `\bibitem` is a robust, dependency-free fallback.
- **Accessibility:** where a key result appears only inside display math, also state
  it once in prose, so it survives text extraction and screen readers.

## Working style

- Make focused edits, rebuild, and report the **actual** compile result
  (errors/warnings) rather than an assumption.
- Don't add packages or restructure the preamble unless needed. Tectonic fetches
  packages on demand, but a minimal, working preamble is far easier to debug.
- Keep the source folder tidy; `build.sh` already moves the compiled PDF to
  `output/` and removes the generated `.pdf`/`.log` left beside the source.
