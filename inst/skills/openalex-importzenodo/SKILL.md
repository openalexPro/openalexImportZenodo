---
name: openalex-importzenodo
description: Import Zenodo deposits into a literature corpus with openalexImportZenodo — download all records of a Zenodo community, a Zenodo search or a list of record IDs/DOIs (zenodo_fetch), keep them up to date without downloading everything again (zenodo_update, check interval, rolling recheck), and get a works corpus in the OpenAlex schema plus a link table from Zenodo's related identifiers (zenodo_links, zenodo_as_corpus). Use when the user wants Zenodo records, datasets, software or reports from a Zenodo community "as a corpus", wants to update a Zenodo download, serve Zenodo deposits with openalexAPI, or asks which deposits cite or supplement which.
---

# openalexImportZenodo: Zenodo deposits as a corpus

openalexImportZenodo downloads Zenodo records into a project folder and builds a works
corpus in OpenAlex's schema from them, plus a link table shaped like OpenAlex's `/links`.
Only Zenodo is used; nothing is requested from OpenAlex, so OpenAlex-only fields
(`cited_by_count`, `topics`, ...) are absent. The package is **alpha at most**: no release,
only on GitHub `dev` (`pak::pak("openalexPro/openalexImportZenodo@dev")`), names and
columns may change.

## Main workflow

```r
library(openalexImportZenodo)

# first call downloads, later calls download only what changed;
# corpus and links are built right away in proj/corpus/ and proj/links/
zenodo_fetch(community = "ipbes", project_folder = "proj")

# a search as a second source (name) in the same project folder
zenodo_fetch(query = "bats AND switzerland", resource_type = "dataset",
             project_folder = "proj", name = "bats", interval = "all")

# specific records (record IDs, concept record IDs or DOIs)
zenodo_fetch(ids = "10.5281/zenodo.13850301",   # or "13850301"
             project_folder = "proj", name = "picked")

zenodo_update("proj")                       # rerun every source with its stored arguments
zenodo_links("proj", target = "zenodo:13850301")   # links into a deposit
zenodo_as_corpus("proj", output = "bats_only", name = "bats")  # copy a subset out

openalexAPI::serve_corpus("proj/corpus", port = 8000)          # browse it
```

`zenodo_example_corpus(output = tempfile())` builds a small corpus offline from seven
shipped IPBES deposits and returns the path of its `corpus/` folder; good for trying
things out.

## Important arguments of `zenodo_fetch()`

- One of `community`, `query` (Zenodo search syntax) or `ids`; narrow with
  `communities`, `resource_type` (e.g. `"dataset"`, `"publication"`), `from` / `to`
  (creation date, `"YYYY-MM-DD"`, `[from, to)`).
- `name` (default `"zenodo"`): the source within `project_folder`. A later call for
  the same `name` must ask for the same records (`community` / `query` / `ids`,
  `communities`, `resource_type`, `from`, `to`, `select`); otherwise use `full = TRUE`
  (downloads everything again).
- `interval`: `"week"`, `"month"`, `"quarter"`, `"year"` or `"all"` — records are
  counted per interval of their creation date and only intervals whose count changed
  are downloaded again. First time `"year"`; `NULL` = as last time. One request per
  interval at 2.2 s each (2013 to now: ~14 by year, ~167 by month, ~725 by week).
- `recheck_interval`, `recheck_per_run`: rolling recheck of a few finer intervals per
  run; `recheck_per_run = 0` switches it off.
- `versions`: `"latest"` (default; one row per deposit, `id` = `zenodo:<concept record ID>`)
  or `"all"` (one row per version, `id` = `zenodo:<record ID>`).
- `stats = TRUE` adds `zenodo_stats` (views, downloads) and `zenodo_stats_date`.
- `select`: store only parts of each record (saves disk, not download time).
- `parquet_split`: `"none"` (default, one `data.parquet`), `"year"`, `"quarter"`,
  `"month"`, or a number of works per file — for big sources.
- `interval`, recheck, `versions`, `stats` and `parquet_split` may change in every call;
  changing `versions`, `stats` or `parquet_split` only rebuilds, no download.

## API key

Optional. With a Zenodo token (no scopes) a page has 100 instead of 25 records.
Settings come from openalexEcosystemCore: the `api_key` setting names a keyring entry,
default `API_zenodo`.

```r
keyring::key_set("API_zenodo")
openalexEcosystemCore::eco_set("openalexImportZenodo", api_key = "<other entry>")
zenodo_fetch(community = "ipbes", project_folder = "proj", api_key = NULL)  # anonymous
```

The environment variable `OPENALEXIMPORTZENODO_API_KEY` also sets the entry name.
The key is used per call and never stored.

## Output layout

```
proj/
  raw/<name>/            stored records (one folder per year or period),
                         _query.json (arguments + last run), _query.html (readable)
  corpus/_dataset.json   writer, prefix "zenodo", id format, fingerprint
  corpus/query=<name>/   data.parquet (or split files), copies of _query.json/.html
  links/query=<name>/    link table: origin, target, link_type, relation,
                         origin_in_corpus, target_in_corpus, zenodo_* columns
```

`zenodo_as_corpus(project_folder, output, name = NULL)` copies `corpus/query=<name>/`
and `links/query=<name>/` to `output/corpus/` and `output/links/` (with its own
`_dataset.json`); `output` must not be inside `project_folder`.

## Pitfalls

- The corpus already exists after `zenodo_fetch()`; `zenodo_as_corpus()` is only
  needed to copy a subset of sources elsewhere.
- An addition and a removal in the same interval leave its count unchanged and are
  missed; use finer intervals or the rolling recheck for active sources.
- Zenodo allows 30 searches per minute; a first download of a big community takes
  hours. If it stops, call `zenodo_fetch()` again with the same arguments: downloaded
  intervals are kept.
- Links are always between deposits (concept records), also with `versions = "all"`.
  Related identifiers of other schemes are not links; they stay in `zenodo_related`.
- `stats` are only as recent as each record's last download.

## Related skills

- `openalex-add-other-sources`: Zenodo next to policy documents and Overton.
- `openalex-serve-corpus`, `openalex-screen-relevance`, `openalex-export-references`:
  what to do with the corpus next.
- `openalex-ecosystemcore`: settings and the keyring entry for the API key.
