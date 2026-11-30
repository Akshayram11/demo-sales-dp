#!/bin/sh
# Copy the project to ~/local-check/demo-ecommerce and swap the Depot gateway for local DuckDB,
# so `vulcan plan/test/evaluate` can run here (no Postgres or Docker on this machine).
# Models are written in the postgres dialect; Vulcan transpiles them for DuckDB.
set -e
SRC="$(cd "$(dirname "$0")/.." && pwd)"
DST="$HOME/local-check/demo-ecommerce"
mkdir -p "$DST"
rsync -a --delete --exclude .git --exclude .logs --exclude '*.duckdb' --exclude '.cache' --exclude '.vulcan' "$SRC"/ "$DST"/ 2>/dev/null \
  || { cp -a "$SRC"/. "$DST"/; rm -rf "$DST/.git"; }
python3 - "$DST/config.yaml" <<'PY'
import re, sys
p = sys.argv[1]
s = open(p).read()
s = re.sub(r"gateways:\n  default:\n    connection:\n      type: depot\n      address: [^\n]*\n",
           "gateways:\n  default:\n    connection:\n      type: duckdb\n      database: ./local.duckdb\n    state_connection:\n      type: duckdb\n      database: ./state.duckdb\n", s)
s = s.replace("dialect: postgres", "dialect: postgres")
open(p, "w").write(s)
PY
echo "local copy ready: $DST"
