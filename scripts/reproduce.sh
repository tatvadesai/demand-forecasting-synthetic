#!/usr/bin/env sh
set -eu

package_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)

Rscript "$package_root/src/generate_synthetic_data.R"
Rscript "$package_root/src/analyse_synthetic_data.R"
"$package_root/scripts/check_public_package.sh"

echo "Synthetic package reproduction passed."
