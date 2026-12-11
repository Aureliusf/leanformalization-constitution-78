<img src="assets/icon.svg" width="64" height="64" alt="">

# LeanFormalization-Constitution-78

A Lean 4 formalization of the Constitución Española de 1978. See
[SCOPE.md](SCOPE.md) for what is modelled and the roadmap, and
[source/](source/) for the official text it is checked against.

## Build

The Nix shell provides `elan`; `elan` installs the Lean version pinned in
`lean-toolchain`.

```sh
nix-shell --run 'lake build'   # local
scripts/boat                     # on a Boat sandbox
scripts/boat lake env lean X.lean  # any command, remotely
```

CI runs on Boat (`runs-on: boat`).

## Layout

| Path | Content |
|---|---|
| `CE78/Reforma.lean` | Título X: reform procedures (arts. 167–168) |
| `source/BOE-A-1978-31229.xml` | Consolidated text from the BOE open data API |
| `scripts/texto` | Prints the text in force of any precepto |
| `scripts/boat` | Remote builds on Boat sandboxes |
| `AGENTS.md` | Conventions and tools for coding agents |
| `SCOPE.md` | Goal, architecture, phases |
