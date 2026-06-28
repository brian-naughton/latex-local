![latex-local — Your LaTeX. Your machine.](assets/social-preview.png)

# latex-local

**Write and compile beautiful LaTeX documents on your own machine — with an AI agent
doing the heavy lifting. Run the whole toolchain locally and never pay for a dedicated
LaTeX platform again.**

A tiny harness that pairs a local [Tectonic](https://tectonic-typesetting.github.io)
LaTeX engine with an AI coding agent (e.g. Claude Code). You edit plain text — or have
the agent edit it for you — and one command turns it into a typeset PDF. Everything
runs locally, and the LaTeX toolchain itself costs nothing.

---

## What is LaTeX?

LaTeX is a markup language for documents — a bit like HTML is for web pages. Instead
of dragging things around in a word processor, you write plain text with simple
commands (`\section{...}`, `\textbf{...}`, `$E = mc^2$`), and a typesetting engine
turns it into a beautifully formatted PDF. It is the standard for academic papers,
theses, and anything heavy on mathematics, citations, or figures, because the output
is consistent, precise, and professional in a way word processors rarely manage.

The historical catch was the toolchain: a traditional LaTeX install meant gigabytes of
software, and the popular cloud editor (Overleaf) puts compile time and features behind
a paywall. This project removes both problems.

## Why this project?

Two things changed:

1. **Frontier AI models now write LaTeX fluently.** Current frontier models — Claude
   Opus 4.8, GPT-5.5, and the like, and increasingly capable open-weight models you can
   run locally — will happily turn your prose, equations, and tables into correct LaTeX
   markup, fix compile errors, and manage references, so you don't have to learn the
   syntax to benefit from it. (Model names date quickly; the point is that the current
   generation is more than capable.)
2. **The whole loop can run locally.** With a single self-contained LaTeX engine
   (Tectonic) and an AI agent that has shell access, the *entire* write → compile →
   read cycle happens on your own machine — and with a local open-weight model, that
   includes the AI itself.

Put together: you can produce publication-grade documents **without ever relying on a
freemium LaTeX platform.** No cloud-editor compile quotas, no rate limits, no feature
paywalls — just your machine, your files, and an AI collaborator. The LaTeX toolchain
itself is free and local; the only possible cost is your AI agent, and that depends on
your provider — with a local open-weight model, even that runs on your own machine for
free. This repository is the small amount of glue that makes the setup turnkey.

## What's in here

| File | What it does |
|------|--------------|
| `build.sh` | Compiles `src/main.tex` → `output/main.pdf` with Tectonic. |
| `setup.sh` | Downloads + checksum-verifies the right Tectonic binary (macOS/Linux) into `.tools/`. |
| `src/main.tex` | A hello-world document that compiles out of the box. |
| `CLAUDE.md` | Conventions for an AI agent authoring LaTeX here (the build loop, the gotchas). |
| `.gitignore` | Keeps the binary and build artefacts out of git. |

## Quick start (scripted)

```sh
git clone https://github.com/brian-naughton/latex-local.git
cd latex-local
./setup.sh        # one-time: downloads Tectonic into .tools/
./build.sh        # compiles src/main.tex -> output/main.pdf
open output/main.pdf      # macOS  (use xdg-open on Linux)
```

The first `./build.sh` also downloads the LaTeX package bundle (cached after that), so
it takes a minute; later builds are quick. Then edit `src/main.tex` — or point your AI
agent at this folder (see below) — and re-run `./build.sh`.

macOS and Linux are the scripted, tested paths; Windows users should see **Manual
setup** below (WSL is the easiest route). `setup.sh` only downloads an official,
checksum-verified Tectonic release — see [`SECURITY.md`](SECURITY.md) for exactly how
that download is verified, or use the manual steps to skip the script entirely.

## Manual setup (do it yourself)

`setup.sh` does nothing but download an official Tectonic release. If you would rather
not run a script that fetches a binary — an entirely reasonable instinct — here is the
same result by hand. You can also paste these steps to an AI agent and have it do them.

1. **Get Tectonic**, by any route you trust:
   - Download the prebuilt binary for your platform from the
     [Tectonic releases page](https://github.com/tectonic-typesetting/tectonic/releases),
     unpack it, and either put the `tectonic` binary on your `PATH` **or** drop it at
     `.tools/tectonic` inside this folder; **or**
   - install via a package manager: `brew install tectonic` (macOS),
     `cargo install tectonic` (if you have Rust), or your Linux distro's package.
2. **Verify:** `tectonic --version` (or `.tools/tectonic --version`).
3. **Build:** `./build.sh`. It uses `.tools/tectonic` if present, otherwise any
   `tectonic` found on your `PATH`.

Identical outcome — zero scripts run on faith.

> **Windows:** use [WSL](https://learn.microsoft.com/windows/wsl/) and follow the Linux
> steps, or download the `pc-windows-msvc` build from the releases page and adapt
> `build.sh`.

## The AI workflow

This harness is designed to be driven by an AI coding agent:

1. Open the folder with your agent (Claude Code, or any LLM with shell access).
2. The agent reads `CLAUDE.md` and learns the conventions — the build command, the
   structure, and the XeTeX quote trap.
3. You describe what you want in plain language; the agent writes/edits `src/main.tex`,
   runs `./build.sh`, reads the compile result, and fixes any errors.
4. You read `output/main.pdf` and ask for changes.

You never have to learn LaTeX syntax to get a LaTeX-quality document — though you will
probably pick some up along the way.

## Conventions & gotchas

The important ones live in `CLAUDE.md`, so your agent picks them up automatically. The
single most important: **Tectonic uses XeTeX, which can silently drop literal
curly/"smart" quotes** — always write ASCII quotes (`` `like this' `` and
`` ``this'' ``). See `CLAUDE.md` for the rest.

## Third-party software & disclaimer

This project is a thin wrapper. It does **not** include, redistribute, or claim any
ownership of the software it orchestrates:

- **Tectonic** — © its authors, under the MIT/Apache-2.0 licences. `setup.sh`
  downloads official releases; it bundles nothing.
- **The TeX/LaTeX ecosystem and package bundle** — © their respective authors, under
  their own licences; fetched on demand by Tectonic.

These remain the property of, and the responsibility of, their respective owners. This
project asserts no rights over them and accepts no responsibility for them. The harness
is provided "as is", without warranty of any kind (see [`LICENSE`](LICENSE)); you run
`setup.sh`, and any software it downloads, at your own discretion and risk.

## Licence

The contents of this repository — the scripts, the sample document, and the docs — are
released under the [MIT licence](LICENSE), © 2026 Brian Naughton. The third-party
software described above keeps its own licences.
