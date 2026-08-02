# poe-trader-data

The built game data poe-trader reads at runtime. English only.

Nothing here is written by hand. `poe-trader-datagen` produces it.

## Contents

| Path | Holds |
|---|---|
| `data/items.ndjson` | every item base, area and currency |
| `data/stats.ndjson` | every stat, its matchers and its trade ids |
| `data/client_strings.json` | UI strings the parser matches against |
| `tables/` | extracted game tables the builder joins against |

## Why ndjson

One record per line. A diff shows which item changed and not that the file
changed. A 3.6 MB JSON array shows the second thing.

## Rebuilding

```sh
poe-trader-datagen --tables-dir tables --out-dir data --game poe2
```

The builder pulls the trade stat and item tables from
`www.pathofexile.com` and joins them against `tables/`.

## Where tables/ comes from

The game ships its data inside bundles. Extracting them needs a bundle
reader, which the reference has in Python and we do not have in Rust yet.

Until then the tables are vendored. See `../STUDY.md` section 8.

## Consuming it

Pin a tag in `workspace.yaml`. A consumer resolves it with
`resolve-spec.sh`, the same way it resolves the config spec.
