# Stage 3 — Project shells

Run ./dev list in the checkout. The existing dev alias also works from project directories. Leave a shell with exit before switching. Each shell adds tools to your inherited environment. Host programs can remain accessible.

| Command | Tools in addition to Git and jq |
|---|---|
| dev | Original Go, Python 3.12, uv, kind and Helm |
| dev go | Go, gopls and Delve (dlv) |
| dev python | Python 3.12, uv and Ruff |
| dev kubernetes | kind, Helm and yq |
| dev infra | Ansible Core plus host Terraform |
| dev ai | Python and Kubernetes profiles plus curl |

Docker and kubectl come from the host. Missing host tools are reported separately and do not fail package checks. No cluster is created or contacted. The AI shell supplies client tools. Keep model services, Python dependencies, secrets and project locks in their existing locations.

The infra check requires Terraform on the host PATH and prints its version. Nix does not install or pin Terraform. Verify project version requirements before using a new host.

## Check the checkout

    ./dev check
    ./dev check go
    ./dev check all
    ./verify.sh

The first run can download substantial dependencies. Checks use the Nix tool paths directly and run version commands. Check an actual project separately. For example, from a Go project run dev go --command go version. Go may select a different toolchain based on go.mod. Run dev python --command python3 --version for Python.

## Maintain

Edit shells/profiles.nix to change named tools. Keys are executable names. The default retains shells/default.nix and its imports. Register new profile names in dev. Register any nonstandard version flags in check.sh. Stage new Nix files before evaluation.

    nix flake check --no-build --all-systems --no-update-lock-file

No Home Manager switch is required for these edits.
