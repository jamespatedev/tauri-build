# tauri-build

A Docker image with everything to build a [Tauri v2](https://v2.tauri.app) desktop app with a Go sidecar for Linux:
Rust, Tauri's Linux build dependencies, Go with cgo, and Node + pnpm. It holds toolchains only; CI mounts the
checkout.

```sh
docker run --rm -v "$PWD:$PWD" -w "$PWD" ghcr.io/jamespatedev/tauri-build:latest pnpm tauri build
```

Status: built for my own projects (the home CI runners' Linux builds).

## What's inside

- Rust stable (`/opt/rustup`, `/opt/cargo`, minimal profile), from rustup-init checked against its published SHA-256.
- Tauri v2's Linux prerequisites: WebKitGTK 4.1, libayatana-appindicator, librsvg, libxdo, OpenSSL, `build-essential`,
  plus `patchelf`, `file` and `rpm` for the bundlers.
- Go (`/usr/local/go`, `CGO_ENABLED=1`, for packages like go-sqlite3), checked against go.dev's SHA-256.
- Node (`/usr/local/node`), checked against nodejs.org's SHASUMS256, and pnpm.
- Ubuntu 24.04 with the security updates available when the image was built.

The toolchain lines are in [`versions`](versions); each build takes the newest release in each line.

## Tags

| Tag | |
| --- | --- |
| `latest` | the newest build |
| `YYYYMMDD` | the build of that day |

Images are rebuilt on every change and monthly, so pin a digest (`tauri-build@sha256:...`) for builds that must not
change. Before a build is pushed it must compile a cgo program and a Rust program linking WebKitGTK. Images are
`linux/amd64` and carry a
[build provenance attestation](https://docs.github.com/en/actions/security-for-github-actions/using-artifact-attestations):

```sh
gh attestation verify oci://ghcr.io/jamespatedev/tauri-build:latest --owner jamespatedev
```
