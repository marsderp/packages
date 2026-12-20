# marsderp packages

Public release host for marsderp apps. The app repos stay private; their release workflows publish here. Nothing in this repo is built here.

| App | Install | Update feed |
| --- | --- | --- |
| Nidi | Scoop, Homebrew, apt/dnf (see [install page](https://marsderp.github.io/packages/nidi/install)) | `nidi-latest` |
| D4 DPS | Scoop | `d4dps-latest` |

Scoop manifests live in [marsderp/scoop-bucket](https://github.com/marsderp/scoop-bucket), Homebrew casks in [marsderp/homebrew-tap](https://github.com/marsderp/homebrew-tap). Both point at files here.

## Layout

| Where | What |
| --- | --- |
| Release `<app>-v<version>` | The packages of one version. URLs never change, so Scoop and Homebrew hashes stay valid. |
| Release `<app>-latest` | Only `latest.json`, the in-app update feed (Tauri updater, minisign-signed packages). Replaced on every release. Installed apps read `https://github.com/marsderp/packages/releases/download/<app>-latest/latest.json`, so never delete or rename this release or this repo. |
| Branch `gh-pages`, folder `<app>/` | Static files on `https://marsderp.github.io/packages/<app>/`, for example Nidi's apt and dnf repositories and install page. Each publish replaces the app's folder in one new orphan commit, so old packages do not pile up. |

## Releasing an app

An app's release job builds and signs its packages into a folder, then runs the shared action from this repo in the same job:

```yaml
      - uses: marsderp/packages@main
        with:
          app: d4dps                  # tags, bucket/<app>.json, Casks/<app>.rb
          version: ${{ inputs.tag }}  # v0.2.0 or 0.2.0
          dist: dist                  # packages, plus latest.json for the updater
          scoop_file: D4DPS_0.2.0_x64_en-US.msi   # optional
          cask_file: ""                           # optional, macOS package
          pages_dir: ""                           # optional, served under <app>/
          token: ${{ secrets.RELEASE_TOKEN }}
```

It is a composite action ([action.yml](action.yml)), not a reusable workflow, so files never pass through Actions artifacts (private repos share a small artifact quota).

`latest.json` may give each platform's `url` as a bare file name; the step turns it into the `<app>-v<version>` release URL. The order is packages, then the Scoop manifest, the cask and Pages, then the feed last, so nothing points at a file that is not there yet. Script: [.github/scripts/publish-app.sh](.github/scripts/publish-app.sh).

A new app needs, once: `bucket/<app>.json` in the bucket and/or `Casks/<app>.rb` in the tap (the step updates version, URL, hash and checkver, not the rest), and the `RELEASE_TOKEN` secret in the app repo.

## RELEASE_TOKEN

One fine-grained personal access token, stored as the `RELEASE_TOKEN` Actions secret in each app repo:

- Resource owner: marsderp
- Repository access: only `marsderp/packages`, `marsderp/scoop-bucket`, `marsderp/homebrew-tap`
- Permissions: Contents, read and write (Metadata read is added automatically)

When it expires, make a new one and update the secret in every app repo.

## License

The workflow, scripts and docs in this repo are MIT ([LICENSE](LICENSE)). The app packages attached to the releases are not covered by it: each app is proprietary, free to download and use, and may not be redistributed or modified. Its own terms come with the app.
