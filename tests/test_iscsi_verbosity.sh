#!/bin/bash

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
ROOT_DIR=$(cd "$SCRIPT_DIR/.." && pwd)

# The resource file defines functions and defaults but does not run collection.
# Replace log_cmd to capture commands without calling iscsiadm or touching a host.
CONFIG_DIR=${CONFIG_DIR:-$SCRIPT_DIR}
. "$ROOT_DIR/bin/supportconfig.rc"
set -euo pipefail
OF=iscsi.log
log_cmd() {
	printf '%s\n' "$2"
}

actual=$(
	for mode in discovery iface host session
	do
		iscsi_mode_info "$mode"
	done
)
expected=$(cat <<'EOF'
iscsiadm -m discovery
iscsiadm -m discovery -P 3
iscsiadm -m iface
iscsiadm -m iface -P 1
iscsiadm -m host
iscsiadm -m host -P 3
iscsiadm -m session
iscsiadm -m session -P 3
EOF
)

if [[ "$actual" != "$expected" ]]; then
	printf 'Unexpected iscsiadm command sequence:\n%s\n' "$actual" >&2
	exit 1
fi

if iscsi_mode_info fw >/dev/null 2>&1; then
	echo 'Unsupported mode was accepted' >&2
	exit 1
fi

echo 'PASS: iscsiadm verbosity is mode-specific'
