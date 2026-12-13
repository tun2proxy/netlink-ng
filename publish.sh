#!/usr/bin/env bash

set -euo pipefail

usage() {
    cat <<'EOF'
Usage:
  ./publish.sh <version> [--dry-run]
  ./publish.sh <version> --execute

Examples:
  ./publish.sh 0.25.0 --dry-run
  ./publish.sh 0.25.0 --execute

Defaults to --dry-run.
EOF
}

if [[ $# -lt 1 || $# -gt 2 ]]; then
    usage
    exit 2
fi

version=$1
mode=${2:---dry-run}

if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+([+-][0-9A-Za-z.-]+)?$ ]]; then
    echo "Error: invalid semantic version: $version" >&2
    exit 2
fi

case "$mode" in
    --dry-run) execute=false ;;
    --execute) execute=true ;;
    *) usage; exit 2 ;;
esac

if [[ ! -f Cargo.toml ]]; then
    echo "Error: run this script from the repository root." >&2
    exit 1
fi

python3 - "$version" <<'PY'
import re
import sys
from pathlib import Path

version = sys.argv[1]
path = Path("Cargo.toml")
text = path.read_text()

workspace_section, separator, rest = text.partition("[workspace.dependencies]")
if not separator:
    raise SystemExit("Error: [workspace.dependencies] section not found")

workspace_section = re.sub(
    r'(?m)^version = "[^"]*"$', f'version = "{version}"', workspace_section, count=1
)

for package in (
    "netlink-packet-audit",
    "netlink-packet-core",
    "netlink-packet-route",
    "netlink-proto",
    "netlink-sys",
):
    pattern = rf'(?m)^({re.escape(package)} = \{{[^}}\n]*?package = "[^"]+", )version = "[^"]+"'
    rest, count = re.subn(
        pattern,
        rf'\1version = "{version}"',
        rest,
        count=1,
    )
    if count != 1:
        raise SystemExit(f"Error: workspace dependency version not found: {package}")

path.write_text(workspace_section + separator + rest)
PY

cargo check --workspace --all-targets --all-features
cargo test --workspace --all-features

crates=(
    netlink-packet-core-ng
    netlink-packet-audit-ng
    netlink-sys-ng
    netlink-packet-route-ng
    netlink-proto-ng
    rtnetlink-ng
)

for crate in "${crates[@]}"; do
    if [[ "$execute" == true ]]; then
        echo "Publishing $crate $version"
        if ! cargo publish --package "$crate" --allow-dirty --registry crates-io; then
            echo "Checking whether $crate $version is already published..."
            if cargo info "$crate@$version" --registry crates-io >/dev/null; then
                echo "$crate $version is already available; skipping. Local changes were not published."
                continue
            fi
            echo "Error: publishing $crate $version failed and its availability could not be confirmed." >&2
            exit 1
        fi

        echo "Waiting for $crate $version to appear on crates.io..."
        for attempt in {1..30}; do
            if cargo info "$crate@$version" --registry crates-io >/dev/null 2>&1; then
                echo "$crate $version is available"
                break
            fi
            if [[ "$attempt" -eq 30 ]]; then
                echo "Error: timed out waiting for $crate $version on crates.io" >&2
                exit 1
            fi
            sleep 10
        done
    else
        echo "Dry run: cargo package --package $crate --allow-dirty --list"
        cargo package --package "$crate" --allow-dirty --list >/dev/null
    fi
done

echo "Updated workspace version to $version."
if [[ "$execute" == false ]]; then
    echo "Commit the version changes before publishing with --execute."
fi
