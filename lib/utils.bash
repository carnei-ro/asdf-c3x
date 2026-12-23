#!/usr/bin/env bash

set -euo pipefail

GH_REPO="https://github.com/c3xdev/c3x"
TOOL_NAME="c3x"
TOOL_TEST="c3x --version"

fail() {
	echo -e "asdf-$TOOL_NAME: $*"
	exit 1
}

curl_opts=(-fsSL)

if [ -n "${GITHUB_API_TOKEN:-}" ]; then
	curl_opts=("${curl_opts[@]}" -H "Authorization: token $GITHUB_API_TOKEN")
fi

sort_versions() {
	sed 'h; s/[+-]/./g; s/.p\([[:digit:]]\)/.z\1/; s/$/.z/; G; s/\n/ /' |
		LC_ALL=C sort -t. -k 1,1 -k 2,2n -k 3,3n -k 4,4n -k 5,5n | awk '{print $2}'
}

list_github_tags() {
	git ls-remote --tags --refs "$GH_REPO" |
		grep -o 'refs/tags/.*' | cut -d/ -f3- |
		sed 's/^v//' |
		grep -E '^[0-9]+\.[0-9]+\.[0-9]+' || true
}

# Lists the tags that have a published GitHub release. Not every tag in the
# c3x repo has one (e.g. v0, v1.0.3), and only releases ship binaries.
list_github_releases() {
	local api_url page body tags
	api_url="${GH_REPO/github.com/api.github.com/repos}/releases"
	page=1
	while :; do
		body="$(curl "${curl_opts[@]}" "$api_url?per_page=100&page=$page")" || return 1
		tags="$(printf '%s\n' "$body" | sed -n 's/.*"tag_name": *"v\{0,1\}\([^"]*\)".*/\1/p')"
		[ -n "$tags" ] || break
		printf '%s\n' "$tags"
		page=$((page + 1))
	done
}

list_all_versions() {
	local versions
	# Fall back to git tags if the GitHub API is unavailable (e.g. rate limited).
	if versions="$(list_github_releases)" && [ -n "$versions" ]; then
		printf '%s\n' "$versions"
	else
		list_github_tags
	fi
}

get_platform() {
	local os
	os="$(uname -s | tr '[:upper:]' '[:lower:]')"
	case "$os" in
	darwin | linux) echo "$os" ;;
	*) fail "Unsupported operating system: $os" ;;
	esac
}

get_arch() {
	local arch
	arch="$(uname -m)"
	case "$arch" in
	x86_64 | amd64) echo "amd64" ;;
	arm64 | aarch64) echo "arm64" ;;
	*) fail "Unsupported architecture: $arch" ;;
	esac
}

release_asset_name() {
	local version="$1"
	echo "${TOOL_NAME}_${version}_$(get_platform)_$(get_arch).tar.gz"
}

download_release() {
	local version filename url
	version="$1"
	filename="$2"

	url="$GH_REPO/releases/download/v${version}/$(release_asset_name "$version")"

	echo "* Downloading $TOOL_NAME release $version..."
	curl "${curl_opts[@]}" -o "$filename" -C - "$url" || fail "Could not download $url"
}

verify_checksum() {
	local version filename url expected actual
	version="$1"
	filename="$2"

	url="$GH_REPO/releases/download/v${version}/checksums.txt"
	expected="$(curl "${curl_opts[@]}" "$url" | awk -v f="$(release_asset_name "$version")" '$2 == f {print $1}')" ||
		fail "Could not download $url"
	[ -n "$expected" ] || fail "No checksum found for $(release_asset_name "$version") in $url"

	if command -v sha256sum >/dev/null 2>&1; then
		actual="$(sha256sum "$filename" | cut -d' ' -f1)"
	elif command -v shasum >/dev/null 2>&1; then
		actual="$(shasum -a 256 "$filename" | cut -d' ' -f1)"
	else
		echo "* sha256sum/shasum not found, skipping checksum verification" >&2
		return 0
	fi

	[ "$actual" = "$expected" ] || fail "Checksum mismatch for $filename (expected $expected, got $actual)"
}

install_version() {
	local install_type="$1"
	local version="$2"
	local install_path="${3%/bin}/bin"

	if [ "$install_type" != "version" ]; then
		fail "asdf-$TOOL_NAME supports release installs only"
	fi

	(
		mkdir -p "$install_path"
		local tool_cmd
		tool_cmd="$(echo "$TOOL_TEST" | cut -d' ' -f1)"

		# The release archive also ships docs; only the binary belongs in bin/.
		test -f "$ASDF_DOWNLOAD_PATH/$tool_cmd" || fail "$tool_cmd not found in $ASDF_DOWNLOAD_PATH."
		cp "$ASDF_DOWNLOAD_PATH/$tool_cmd" "$install_path/$tool_cmd"
		chmod +x "$install_path/$tool_cmd"
		test -x "$install_path/$tool_cmd" || fail "Expected $install_path/$tool_cmd to be executable."

		echo "$TOOL_NAME $version installation was successful!"
	) || (
		rm -rf "$install_path"
		fail "An error occurred while installing $TOOL_NAME $version."
	)
}
