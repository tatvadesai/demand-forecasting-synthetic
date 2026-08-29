#!/usr/bin/env sh
set -eu

package_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
restricted_pattern='private[-]original|private[ ]business[ ]data|original[ ]git[ ]history|customer[_ -]?id|supplier[_ -]?id|invoice[_ -]?(id|number)'

if ! command -v rg >/dev/null 2>&1; then
  echo "Required dependency is missing: rg (ripgrep). Install it with 'brew install ripgrep' on macOS or see https://github.com/BurntSushi/ripgrep#installation." >&2
  exit 1
fi

if find "$package_root" -type l | grep -q .; then
  echo "Symbolic link detected in the public package." >&2
  exit 1
fi

if rg -n -i --hidden --no-ignore -e "$restricted_pattern" "$package_root"; then
  echo "Restricted identifier detected in the public package." >&2
  exit 1
else
  scan_status=$?
  if [ "$scan_status" -ne 1 ]; then
    echo "The full public-package privacy scan could not complete." >&2
    exit "$scan_status"
  fi
fi

if find "$package_root" -type d \( -name '.git' -o -name '.Rproj.user' \) | grep -q .; then
  echo "Private history or session directory detected in the public package." >&2
  exit 1
fi

for required_file in \
  "$package_root/data/synthetic_weekly_demand.csv" \
  "$package_root/docs/generated/metrics.csv" \
  "$package_root/docs/generated/synthetic-results.md" \
  "$package_root/docs/generated/figures/holdout-forecast.svg"; do
  if [ ! -s "$required_file" ]; then
    echo "Required reproducible artifact is missing: $required_file" >&2
    exit 1
  fi
done

unexpected_csv=$(find "$package_root" -type f -iname '*.csv' \
  ! -path "$package_root/data/synthetic_weekly_demand.csv" \
  ! -path "$package_root/docs/generated/metrics.csv" -print -quit)
if [ -n "$unexpected_csv" ]; then
  echo "Unexpected CSV detected in the public package: $unexpected_csv" >&2
  exit 1
fi

if find "$package_root" -type f \( -iname '*.xls' -o -iname '*.xlsx' -o -iname '*.xlsm' \
  -o -iname '*.rds' -o -iname '*.rdata' -o -iname '*.parquet' -o -iname '*.feather' \
  -o -iname '*.db' -o -iname '*.sqlite' \) | grep -q .; then
  echo "Restricted data file type detected in the public package." >&2
  exit 1
fi

echo "Public-package privacy scan passed."
