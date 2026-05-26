#!/bin/bash
# Hermes Portable — sync a repo-local venv/bin/hermes shim for `hermes doctor`.
#
# The real virtualenv lives on local disk (see launch.sh / setup-unix.sh) because
# USB/exFAT cannot host uv's hardlinks. Upstream doctor only looks under
# src/hermes-agent/venv or .venv, so we install a tiny wrapper there.
#
# Usage: sync-doctor-shim.sh <portable-root> <active-venv-path>

set -e

PORTABLE_ROOT="$1"
VIRTUAL_ENV="$2"

if [ -z "$PORTABLE_ROOT" ] || [ -z "$VIRTUAL_ENV" ]; then
    echo "Usage: $0 <portable-root> <active-venv-path>" >&2
    exit 1
fi

HERMES_SRC="$PORTABLE_ROOT/src/hermes-agent"
REAL_HERMES="$VIRTUAL_ENV/bin/hermes"

if [ ! -d "$HERMES_SRC" ] || [ ! -x "$REAL_HERMES" ]; then
    exit 0
fi

SHIM_BIN="$HERMES_SRC/venv/bin/hermes"
mkdir -p "$(dirname "$SHIM_BIN")"

cat > "$SHIM_BIN" <<EOF
#!/bin/sh
exec "$REAL_HERMES" "\$@"
EOF
chmod +x "$SHIM_BIN"
