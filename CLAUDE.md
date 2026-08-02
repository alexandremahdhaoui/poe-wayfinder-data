# CLAUDE.md — poe-trader-data

Read `~/.claude/CLAUDE.md` then `../CLAUDE.md`. Both apply.

## Never hand edit anything in data/

`poe-trader-datagen` writes those files. A hand edit survives until the next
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
