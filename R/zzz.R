.onLoad <- function(libname, pkgname) {
  openalexEcosystemCore::eco_register(
    "openalexImportZenodo",
    api_key = openalexEcosystemCore::eco_setting(
      "API_zenodo",
      openalexEcosystemCore::eco_is_string,
      "Keyring entry of the Zenodo API key"
    )
  )
}
