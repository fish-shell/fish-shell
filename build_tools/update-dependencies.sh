#!/bin/sh

set -ex

command -v curl
command -v jq
command -v rustup
command -v updatecli
command -v uv
sort --version-sort </dev/null

uv lock --check

update_gh_action() {
    repo=$1
    version=$(curl -fsS "https://api.github.com/repos/$repo/releases/latest" | jq -r .tag_name)
    [ -n "$version" ]
    tag_oid=$(git ls-remote "https://github.com/$repo.git" "refs/tags/$version" | cut -f1)
    [ -n "$tag_oid" ]
    workflow_files=$(find .github/workflows -name '*.yml' -type f)
    # shellcheck disable=2086
    grep "\buses: $repo@\S\+\( \+#.*\)\?" $workflow_files
    # shellcheck disable=2086
    sed -i "s|\buses: $repo@\S\+\( \+#.*\)\?|\
uses: $repo@$tag_oid # $version, build_tools/update-dependencies.sh|g" \
        $workflow_files
}

update_gh_action actions/checkout
update_gh_action actions/download-artifact
update_gh_action actions/github-script
update_gh_action actions/upload-artifact
update_gh_action astral-sh/setup-uv
update_gh_action dessant/lock-threads
update_gh_action EmbarkStudios/cargo-deny-action
update_gh_action msys2/setup-msys2
update_gh_action softprops/action-gh-release
update_gh_action vmactions/freebsd-vm

updatecli "${@:-apply}"

workspace_root=$(dirname "$0")/..
sed -i "s/exclude-newer = .*/exclude-newer = $(date --date='7 days ago' --iso-8601)T00:00:00Z" \
    "$workspace_root"/pyproject.toml
# Python version constraints or date (for cooldown) may have changed.
uv lock --upgrade

from_gh() {
    repo=$1
    branch=$2
    path=$3
    destination=$4
    contents=$(curl -fsS https://raw.githubusercontent.com/"${repo}"/refs/heads/"${branch}"/"${path}")
    printf '%s\n' "$contents" >"$destination"
}

from_gh ridiculousfish/widecharwidth master widechar_width.rs crates/widecharwidth/src/widechar_width.rs
from_gh ridiculousfish/littlecheck master littlecheck/littlecheck.py tests/littlecheck.py
from_gh catppuccin/fish main themes/catppuccin-frappe.theme share/themes/catppuccin-frappe.theme
from_gh catppuccin/fish main themes/catppuccin-macchiato.theme share/themes/catppuccin-macchiato.theme
from_gh catppuccin/fish main themes/catppuccin-mocha.theme share/themes/catppuccin-mocha.theme

# Update Cargo.lock
cargo update
# Update Cargo.toml and Cargo.lock
cargo +nightly -Zunstable-options update --breaking
