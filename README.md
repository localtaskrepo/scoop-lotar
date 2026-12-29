# Scoop bucket for localtaskrepo CLIs

This repository hosts the Scoop manifests for the `lotar`, `autospec` and `harnessmux` CLIs.
For `lotar`, each tag update publishes a fresh manifest in `bucket/` that points at the signed Windows release uploaded from the main repository.

## Usage

```bash
scoop bucket add lotar https://github.com/localtaskrepo/scoop-lotar
scoop install lotar
scoop install autospec
scoop install harnessmux
```

## Updating autospec and harnessmux

`.github/workflows/autospec.yml` and `.github/workflows/harnessmux.yml` look for a new stable release every 6 hours,
check the archives against the release's checksums, push the new version and checksums to `bucket/`, and install it on
Windows (autospec on x64, harnessmux on x64 and ARM). Start one by hand with `gh workflow run autospec.yml` or
`gh workflow run harnessmux.yml`.
