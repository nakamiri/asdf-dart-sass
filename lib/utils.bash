#!/usr/bin/env bash

set -euo pipefail

GH_REPO="https://github.com/sass/dart-sass"
TOOL_NAME="dart-sass"
TOOL_TEST="sass --version"

fail() {
	echo -e "asdf-$TOOL_NAME: $*"
	exit 1
}

curl_opts=(-fsSL)

# NOTE: You might want to remove this if <YOUR TOOL> is not hosted on GitHub releases.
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
		sed 's/^v//' # NOTE: You might want to adapt this sed to remove non-version strings from tags
}

get_platform() {
	if [ -n "${ASDF_DART_SASS_PLATFORM:-}" ]; then
		printf "%s\n" "$ASDF_DART_SASS_PLATFORM"
		return 0
	else
		local os arch
		os="$(uname -s)"
		arch="$(uname -m)"

		case "$os" in
		Darwin)
			case "$arch" in
			x86_64) printf "macos-x64\n" ;;
			arm64) printf "macos-arm64\n" ;;
			*)
				fail "Unsupported macOS architecture: $arch"
				;;
			esac
			;;
		Linux)
			case "$arch" in
			x86_64) printf "linux-x64\n" ;;
			aarch64 | arm64) printf "linux-arm64\n" ;;
			*)
				fail "Unsupported Linux architecture: $arch"
				;;
			esac
			;;
		MINGW* | MSYS* | CYGWIN*)
			fail "Windows platforms are not supported. Consider using WSL or set ASDF_DART_SASS_PLATFORM explicitly."
			;;
		*)
			fail "Unsupported operating system: $os"
			;;
		esac
	fi
}

archive_extension() {
	case "$1" in
	windows-*) printf "zip\n" ;;
	*)
		printf "tar.gz\n"
		;;
	esac
}

list_all_versions() {
	list_github_tags
}

download_release() {
	local version filename platform extension base_filename tag url
	version="$1"
	filename="$2"
	platform="${3:-$(get_platform)}"
	extension="$(archive_extension "$platform")"
	base_filename="dart-sass-${version}-${platform}.${extension}"

	echo "* Downloading $TOOL_NAME release $version for $platform..."
	for tag in "$version" "v$version"; do
		url="$GH_REPO/releases/download/$tag/$base_filename"
		if curl "${curl_opts[@]}" -o "$filename" -C - "$url"; then
			return 0
		fi
		rm -f "$filename"
	done

	fail "Could not download release $base_filename"
}

install_version() {
	local install_type="$1"
	local version="$2"
	local install_path="$3"

	if [ "$install_type" != "version" ]; then
		fail "asdf-$TOOL_NAME supports release installs only"
	fi

	(
		rm -rf "$install_path"
		mkdir -p "$install_path"
		cp -R "$ASDF_DOWNLOAD_PATH"/. "$install_path"/

		local tool_cmd
		tool_cmd="$(echo "$TOOL_TEST" | cut -d' ' -f1)"

		if [ -f "$install_path/$tool_cmd" ]; then
			mkdir -p "$install_path/bin"
			ln -sf "../$tool_cmd" "$install_path/bin/$tool_cmd"
		fi

		test -x "$install_path/bin/$tool_cmd" || fail "Expected $install_path/bin/$tool_cmd to be executable."

		echo "$TOOL_NAME $version installation was successful!"
	) || (
		rm -rf "$install_path"
		fail "An error occurred while installing $TOOL_NAME $version."
	)
}
