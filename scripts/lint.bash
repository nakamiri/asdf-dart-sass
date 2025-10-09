#!/usr/bin/env bash

set -euo pipefail

shellcheck --shell=bash --external-sources \
	bin/* --source-path=lib/ \
	lib/*.bash \
	scripts/*.bash

shfmt --language-dialect bash --diff \
	bin \
	lib \
	scripts
