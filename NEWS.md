# openalexImportZenodo 0.0.0.9000

* Agent skill `openalex-importzenodo` in `inst/skills` (STANDARD P11, openalexPro/openalexPro_Ecosystem#7); install it with `openalexEcosystemCore::skill_install(which = "packages")`.

* **Breaking:** argument names follow STANDARD P10 (openalexPro/openalexPro_Ecosystem#8):
  `zenodo_as_corpus(output)` and `zenodo_example_corpus(output)` (were `out`).

* Uses the shared helpers of openalexEcosystemCore (openalexPro/openalexPro_Ecosystem#8).
  `_query.json` records the package version as `writer: "openalexImportZenodo <version>"`
  (was the field `openalexImportZenodo`); `name` is checked by `eco_check_name()`, which also
  rejects Windows device names such as `con` and names ending in `.` (L3); requests also honour
  a `Retry-After` header.

* Follows STANDARD 0.2 (openalexPro/openalexPro_Ecosystem#8): OpenAlex IDs are bare (`W…`). This package writes no OpenAlex IDs, so only `Config/openalexPro/standard` and the `standard` field of `_dataset.json` change.

* Breaking: the API key now comes from the openalexEcosystemCore settings: the `api_key`
  setting is the name of the keyring entry (default `"API_zenodo"`); change it with
  `openalexEcosystemCore::eco_set("openalexImportZenodo", api_key = "<entry>")` (on CI use
  `R_KEYRING_BACKEND=env`). `zenodo_api_key()` is removed; the option
  `openalexImportZenodo$api_key` and the environment variable `openalexImportZenodo.api_key`
  are no longer read (openalexPro/openalexPro_Ecosystem#8).

* Requires R >= 4.5, the ecosystem minimum (openalexPro/openalexPro_Ecosystem#8).

* Imports `openalexEcosystemCore` (the renamed `openalexStandard`; openalexPro/openalexPro_Ecosystem#8).

* Follows the openalexPro ecosystem standard (STANDARD.md 0.1;
  openalexPro/openalexPro_Ecosystem#6): the corpus folder gets a `_dataset.json` (writer,
  prefix `zenodo`, `id_format`, data fingerprint; written with openalexStandard, now in Imports), and `zenodo_example_corpus()` builds a small corpus offline
  from seven shipped IPBES deposits (used by the tests and the ecosystem's compliance checks).
* **Link table changes:** `relation` holds the DataCite relation type (`Cites`, `IsPartOf`,
  `IsSupplementTo`, ...; capitalised as in DataCite), as the ecosystem standard asks; the
  other extra columns carry the `zenodo_` prefix (`zenodo_relation_declared`,
  `zenodo_scheme`, `zenodo_related_type`, `zenodo_declared_on`); link ends that are neither a corpus deposit, a DOI nor a URL are
  written as `<scheme>:<identifier>` (e.g. `isbn:978-...`, `handle:...`); handles that are
  DOIs are written as DOIs; related identifiers of other schemes are no longer links (they
  stay in `zenodo_related`). Rebuild existing corpora with `zenodo_update()`.
* First version: `zenodo_fetch()` (communities, searches, record lists; incremental update by
  interval counts, rolling recheck and `updated` date), which also builds the Zenodo-only works
  corpus and link table, `zenodo_links()`, `zenodo_update()`, `zenodo_as_corpus()`.
* `api_key` argument of `zenodo_fetch()` and `zenodo_update()`, default `zenodo_api_key()`
  (as `pro_api_key()` in openalexPro).
