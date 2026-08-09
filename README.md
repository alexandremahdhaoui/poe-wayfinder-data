# poe-wayfinder-data

The built game data PoE Wayfinder reads, compiled into the binary that reads
it. English only.

Nothing here is written by hand. `poe-wayfinder-datagen` produces it.

## Contents

| Path | Holds |
|---|---|
| `data/poe1/stats.ndjson` | every PoE1 stat, its matchers and its trade ids |
| `data/poe1/items.ndjson` | every PoE1 item base, area and currency |
| `data/poe2/stats.ndjson` | the same for PoE2 |
| `data/poe2/items.ndjson` | the same for PoE2 |
| `data/poe2/augments.ndjson` | runes and soul cores, and what each grants |
| `tables/` | extracted game tables the builder joins against. Empty today. |
| `src/lib.rs` | `include_bytes!` over the above, so consumers need no files |

## Provenance

None of the data below is ours, and none of it is covered by this repository's
licence. It is redistributed so the tool can talk to the trade site.

| File | Where it comes from |
|---|---|
| `stats.ndjson`, `items.ndjson` | built by `poe-wayfinder-datagen` from the public trade API at `www.pathofexile.com/api/trade/data/*` and `/api/trade2/data/*` |
| `augments.ndjson` | derived from Exiled Exchange 2's `renderer/public/data/en/items.ndjson`, an MIT licensed repository whose data is itself from the game |
| `tables/` | extracted from the game bundles. **Currently empty**, only a `.gitkeep`. Nothing from the bundles is committed. |

The item, stat and rune tables are the property of Grinding Gear Games. This
project is not affiliated with or endorsed by them.

`stats.ndjson` and `items.ndjson` refresh themselves at runtime from the same
API, so a stale copy here costs nothing. `augments.ndjson` cannot: no API
serves it, so the committed copy is the only source.

## Why ndjson

One record per line. A diff shows which item changed and not that the file
changed. A 5 MB JSON array shows the second thing.

## Rebuilding

```sh
poe-wayfinder-datagen --tables-dir tables --out-dir data/poe2 --game poe2
poe-wayfinder-datagen --augments-only data/poe2
```

The builder pulls the stat and item tables from `www.pathofexile.com` and joins
them against `tables/`. The augments pass reads the Exiled Exchange 2 checkout
beside this workspace.

## Where tables/ comes from

The game ships its data inside bundles. Extracting them needs a bundle reader,
which the reference has in Python and we do not have in Rust yet.

Until then the tables would be vendored. See `../STUDY.md` section 8.

## Consuming it

By path, as a crate. `src/lib.rs` exposes every table as a `&'static [u8]`, so
the binary carries its own data and ships as one file:

```toml
poe-wayfinder-data = { path = "../poe-wayfinder-data" }
```

A missing or truncated file is therefore a **compile** error downstream, not a
runtime one. `data/` must stay committed.

## Licence

Apache License 2.0, see `LICENSE`. That covers the builder output format and
this repository's own files, not the game data described under Provenance.
