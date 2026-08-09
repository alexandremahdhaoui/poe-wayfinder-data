# CLAUDE.md — poe-wayfinder-data

Read `~/.claude/CLAUDE.md` then `../CLAUDE.md`. Both apply.

## This is a crate, not just files

`src/lib.rs` compiles every file under `data/` into whatever links it, with
`include_bytes!`. `poe-wayfinder-app` depends on it by path, so the overlay exe
carries its own game data and needs no `--data-dir` and no folder beside it.

That means a missing or truncated data file is a **compile** error in every
crate downstream, not a runtime one. It also means `data/` must be committed.
It is not gitignored here, unlike the datagen scratch output in
`poe-wayfinder-app/data-poe1/` and `data-poe2/`.

Layout is `data/<game>/<table>.ndjson`. The game directory is part of the
`include_bytes!` path, so renaming one breaks the build rather than silently
serving PoE2 tables to a PoE1 item.

`augments.ndjson` exists for poe2 only. It comes from the game bundles and not
from any API, so unlike stats and items it cannot be refreshed at runtime.

## Never hand edit anything in data/

`poe-wayfinder-datagen` writes those files. A hand edit survives until the next
rebuild and then vanishes, and nobody will remember it was there.

If a record is wrong the builder is wrong. Fix the builder.

## English only

The reference builds nine languages and ships about 20 MB. We build one and
ship 3.6 MB.

Do not add a language without being asked. It is not a small change: the stat
matchers are per language and the trade ids are not.

## Records are sorted

The builder sorts by a stable key before writing. Two runs against the same
input produce byte identical files, so a diff means the game data changed.

Never make the builder emit in hash order.

## tables/ is vendored on purpose

25 files extracted from the game bundles. The extractor is Python in the
reference and we have not ported it.

Vendoring is the honest interim answer. Do not pull them from a random
mirror at build time. That would put an unaudited host back in the path.

## Validate

```sh
forge test-all
```

The `validate` stage checks every line parses and that the required fields
are present. It is cheap and it catches a truncated build.

One parser process per file, never one per line. These files hold up to 14000
records each, and a process per record turned a two second stage into a twenty
minute one. The old loop looked fine only because `data/` was empty and the
glob matched nothing.
