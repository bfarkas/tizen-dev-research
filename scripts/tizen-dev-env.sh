# Source this file from any Tizen project checkout:
#
#   source /path/to/tizen-dev-research/scripts/tizen-dev-env.sh
#
# Local values are read from ~/.config/tizen-dev/config.sh (or the file named
# by TIZEN_DEV_CONFIG). That file is deliberately outside every repository.
# This loader contains no credentials and no machine-specific values.

_tizen_env_config="${TIZEN_DEV_CONFIG:-${XDG_CONFIG_HOME:-$HOME/.config}/tizen-dev/config.sh}"

if [ -r "$_tizen_env_config" ]; then
  _tizen_env_mode="$(stat -f '%Lp' "$_tizen_env_config" 2>/dev/null || stat -c '%a' "$_tizen_env_config" 2>/dev/null || true)"
  case "$_tizen_env_mode" in
    600|400) ;;
    "") ;;
    *) echo "warning: $_tizen_env_config is readable by other users (mode $_tizen_env_mode); chmod 600 it" >&2 ;;
  esac
  # Local, user-owned development settings.
  # shellcheck disable=SC1090
  . "$_tizen_env_config"
else
  echo "tizen-dev: no local config at $_tizen_env_config; using environment and defaults" >&2
fi

export TIZEN_SDK="${TIZEN_SDK:-$HOME/tizen-studio}"
: "${TV_HOST:=}"
: "${TV_SDB_PORT:=26101}"
# Always derived, so sourcing again picks up a changed address.
TV_SDB_TARGET="${TV_HOST:+$TV_HOST:$TV_SDB_PORT}"
: "${TIZEN_PROFILE:=}"
: "${DEV_HOST:=}"

export TIZEN_SDK TV_HOST TV_SDB_PORT TV_SDB_TARGET TIZEN_PROFILE DEV_HOST

unset _tizen_env_config _tizen_env_mode
