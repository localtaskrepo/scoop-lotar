# Scoop bucket for localtaskrepo CLIs

This repository hosts the Scoop manifests for the `lotar`, `autospec` and `harnessmux` CLIs.
For `lotar` and `autospec`, each tag update publishes a fresh manifest in `bucket/` that points at the signed Windows release uploaded from the matching main repository.

## Usage

```bash
scoop bucket add lotar https://github.com/localtaskrepo/scoop-lotar
scoop install lotar
scoop install autospec
scoop install harnessmux
```

## Updating harnessmux

`.github/workflows/harnessmux.yml` looks for a new stable release every 6 hours, checks the archives against its
`SHA256SUMS`, pushes the new version and checksums to `bucket/harnessmux.json`, and installs it on Windows x64 and
ARM. Start it by hand with `gh workflow run harnessmux.yml`.
