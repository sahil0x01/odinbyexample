# Odin by Example

Hands-on introduction to the [Odin programming language](https://odin-lang.org)
through annotated, runnable example programs — 55 complete programs across nine
chapters, each with its real output, a short explanation, and the one gotcha
that usually bites people.

Live at [odinbyexample.com](https://odinbyexample.com).

## How it works

Every example is a folder with three files:

```
examples/<chapter>/<nn-slug>/
  <slug>.odin     the complete program, exactly what the page shows
  <slug>.md       the prose: front matter + lead + explanation
  output.txt      generated stdout — never typed by hand
```

The `.md` body has a lead paragraph, the markers `<!-- code: ... -->` and
`<!-- output: ... -->` (the build inserts the code and output blocks there),
and the explanation paragraphs after them. Front matter:

```yaml
title: Fixed arenas
slug: fixed-arena
chapter: memory-and-context
order: 2
run: odin run fixed-arena.odin -file
gotcha: "mem.Arena panics with 'Allocation on uninitialized Arena allocator' unless you call mem.arena_init with a buffer first."
glossary: [arena, context]
related: [dynamic-arena, the-context]
odin: dev-2026-12
# optional:
exit: 42              # expected exit status, when the program ends by panicking
nondeterministic: true  # output is regenerated, not compared (timings, tests)
display: true         # needs a window; only run with --display
```

The content is files because the output must be the compiler's. The site is an
Astro app that reads these folders at build time; nothing is typed into a CMS.

## Verify the examples

The pinned release is in `odin-version.txt` (currently `dev-2026-12`).

```bash
scripts/verify.sh                 # build with -vet, run, fail on output drift
scripts/verify.sh --refresh       # rewrite output.txt from real runs
scripts/verify.sh --only=switch   # one example
scripts/verify.sh --display       # also run examples that open a window
```

`verify.sh` is the only thing that writes `output.txt`: it builds each program
with `odin build <slug>.odin -file -vet`, runs the `run:` command, and compares
stdout with the committed file. Anything that no longer compiles or prints
different output fails the script. Run it in CI and on every Odin release.

## Build the site

```bash
cd site
pnpm install
pnpm dev        # http://localhost:4321
pnpm build      # static site in site/dist
```

Pages: `/` (pitch, how to run an example, full table of contents),
`/<slug>/` (one example), `/about/`, `/llms.txt`, `/llms-full.txt`,
`/sitemap.xml`, `/robots.txt`, `/404.html`, and `/examples/<slug>` for the raw
download link.

## Project structure

```
examples/                one folder per example, grouped by chapter
scripts/verify.sh        the only writer of output.txt
site/                    Astro static site (source of the pages)
odin-version.txt         the pinned Odin release
docs/structure.md        the site and content structure spec
```

## Adding an example

1. Create `examples/<chapter>/<nn-slug>/` with `<slug>.odin` and `<slug>.md`.
2. Write the program as one complete `package main` file, ideally under 40
   lines and never over 60, and make its output deterministic (seed the RNG;
   never print addresses, timings or map iteration order).
3. Run `scripts/verify.sh --refresh --only=<slug>`; read `output.txt`, make
   sure the prose and the gotcha describe what really happened.
4. Add the program's two or three related slugs to the front matter and run
   the full `scripts/verify.sh`.

## License

MIT
