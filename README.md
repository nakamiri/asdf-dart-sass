# asdf-dart-sass [![Build](https://github.com/nakamiri/asdf-dart-sass/actions/workflows/build.yml/badge.svg)](https://github.com/nakamiri/asdf-dart-sass/actions/workflows/build.yml) [![Lint](https://github.com/nakamiri/asdf-dart-sass/actions/workflows/lint.yml/badge.svg)](https://github.com/nakamiri/asdf-dart-sass/actions/workflows/lint.yml)

asdf plugin for [`dart-sass`](https://github.com/sass/dart-sass), downloading prebuilt binaries from the official GitHub releases.

## Installation

```shell
asdf plugin add dart-sass https://github.com/nakamiri/asdf-dart-sass.git
```

## Usage

```shell
# Show all available versions
asdf list-all dart-sass

# Install the latest stable release
asdf install dart-sass latest

# Select the version you want to use
asdf global dart-sass latest
```

Verify the installation with `sass --version`.

## Dependencies

- `bash`
- `curl`
- `tar`
- `unzip` (only required when targeting a Windows archive through `ASDF_DART_SASS_PLATFORM`)

## Configuration

The plugin automatically picks the matching release for the current operating system and CPU architecture. To override it explicitly, set the environment variable before installing:

```shell
export ASDF_DART_SASS_PLATFORM=linux-arm64
```

Accepted values: `linux-x64`, `linux-arm64`, `macos-x64`, `macos-arm64`. Windows native platforms are not supported; use WSL or another Unix-like environment if necessary.

## Development

```shell
asdf plugin add shellcheck https://github.com/luizm/asdf-shellcheck.git
asdf plugin add shfmt https://github.com/luizm/asdf-shfmt.git
asdf install

scripts/format.bash
scripts/lint.bash
```

## License

[MIT](LICENSE)
