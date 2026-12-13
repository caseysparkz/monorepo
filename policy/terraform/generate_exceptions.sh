#!/usr/bin/env bash
# Author:       Casey Sparks
# Date:         December 13, 2026
# Description:  Pre-generate an ignore list for OPA tests.

set -euo pipefail

awk '
/(\/\/|#)[[:space:]]*rego:ignore/ {
    ignore = 1
    next
}
ignore && /^[[:space:]]*resource[[:space:]]+"/ {
    gsub(/^[[:space:]]*resource[[:space:]]+/, "")
    split($0, parts, "\"")
    printf "%s.%s\n", parts[2], parts[4]
    ignore = 0
    next
}
ignore && /^[[:space:]]*[^[:space:]]/ && !/^[[:space:]]*$/ && !/^[[:space:]]*\/\// && !/^[[:space:]]*#/ {
    ignore = 0
}
' "${@}" | sort --unique | jq --raw-input --null-input '{"ignored": [inputs]}'
