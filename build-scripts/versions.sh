# Sourced by the other build scripts. Reads the versions this pack pins so the
# scripts and docker-compose never drift from them. Needs $PACK_ROOT to be set.

toml_value() { # file key
  sed -n "s/^$2 = \"\(.*\)\"\$/\1/p" "$1" | head -n 1
}

PACK_VERSION=$(toml_value "$PACK_ROOT/pack.toml" version)
MC_VERSION=$(toml_value "$PACK_ROOT/pack.toml" minecraft)
FORGE_VERSION=$(toml_value "$PACK_ROOT/pack.toml" forge)
LWJGL3IFY_VERSION=$(toml_value "$PACK_ROOT/mods/lwjgl3ify.pw.toml" filename | sed 's/^lwjgl3ify-//; s/\.jar$//')

for name in PACK_VERSION MC_VERSION FORGE_VERSION LWJGL3IFY_VERSION; do
  eval "value=\$$name"
  if [ -z "$value" ]; then
    echo "Could not read $name from pack.toml / mods/lwjgl3ify.pw.toml" >&2
    exit 1
  fi
done
