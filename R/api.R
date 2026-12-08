# Copied from zenodo-openalex-collection (R/api_key.R, R/zenodo_get.R); adapted.

# Token for zenodo_get(): zenodo_fetch() sets `.token$key` for its run ("" = anonymous);
# outside of it, eco_key("openalexImportZenodo").
.token <- new.env()
zenodo_token <- function() {
  .token$key %||% openalexEcosystemCore::eco_key("openalexImportZenodo") %||% ""
}
# GET a Zenodo API URL and return the parsed JSON, in the InvenioRDM format.
# Sends the Zenodo token (zenodo_token()) when there is one (allows 100 records per page).
# Zenodo allows 30 search requests per minute (also with a token): evenly spaced at one
# request per 2.2 s (~27/min); a 429 waits until Zenodo's rate limit window resets.
# Vector arguments (e.g. `type`) are repeated in the URL; NULL arguments are left out.
# Requests are counted in openalexEcosystemCore::eco_requests("zenodo") (reported in _query.json).
zenodo_get <- function(url, ...) {
  req <- openalexEcosystemCore::eco_request(
    url,
    ...,
    rate = 1 / 2.2,
    realm = "zenodo"
  ) |>
    httr2::req_headers(Accept = "application/vnd.inveniordm.v1+json")
  token <- zenodo_token()
  if (nzchar(token)) {
    req <- httr2::req_auth_bearer_token(req, token)
  }
  openalexEcosystemCore::eco_requests("zenodo", 1)
  req |>
    httr2::req_perform() |>
    httr2::resp_body_json()
}

# Records per page: 100 with a token, 25 anonymously.
zenodo_page_size <- function() if (nzchar(zenodo_token())) 100 else 25
