#!/bin/zsh

# The script loads the configuration files from the repository to the user's home directory.
#
# Usage:
#   ./Scripts/LoadConfigurationFiles.sh [--env <environment>]
#
#   --env <environment>  Which machine environment's configuration to load.
#                        Only the shell (.zshrc) configuration is environment
#                        specific. Karabiner and Hammerspoon are shared by all
#                        machines and are not affected by this option.
#                        Defaults to "default".
#
# The .zshrc of an environment is stored at:
#   Shell/oh-my-zsh/<environment>/.zshrc

DEFAULT_ENV="default"
ENVIRONMENT=""
SCRIPT_NAME="$0"

print_usage() {
  echo "Usage: $(basename "${SCRIPT_NAME}") [--env <environment>]"
  echo "  --env <environment>  Machine environment name (default: ${DEFAULT_ENV})"
  echo "                       Loads Shell/oh-my-zsh/<environment>/.zshrc"
}

# Parse arguments
while [ $# -gt 0 ]; do
  case "$1" in
    --env)
      if [ -z "$2" ]; then
        echo "Error: --env requires a value"
        print_usage
        exit 1
      fi
      ENVIRONMENT="$2"
      shift 2
      ;;
    --env=*)
      ENVIRONMENT="${1#--env=}"
      shift
      ;;
    -h|--help)
      print_usage
      exit 0
      ;;
    *)
      echo "Error: unknown argument '$1'"
      print_usage
      exit 1
      ;;
  esac
done

if [ -z "$ENVIRONMENT" ]; then
  ENVIRONMENT="$DEFAULT_ENV"
fi

CURRENT_PATH=$(pwd)
SCRIPT_PATH=$(dirname "$0")
echo "Move to ${SCRIPT_PATH}"
cd "$SCRIPT_PATH"
REPOSITORY_PATH=$(git rev-parse --show-toplevel)

# Shared functions
# Restart application function with its name
restart_app() {
  local app_name="$1"
  app_pid=$(pgrep "$app_name")

  if [ -n "$app_pid" ]; then
    kill "$app_pid"
    echo "Kill process $app_name (PID: $app_pid)"
  else
    echo "$app_name is not running"
  fi

  open -a "$app_name"
  echo "Start $app_name"
}

# Restart Karabiner-Elements console user server.
# The launchd label changed in newer Karabiner-Elements versions, so try the
# versioned label first and fall back to the legacy one.
restart_karabiner_console_user_server() {
  local uid
  uid=$(id -u)
  local candidates=(
    "org.pqrs.service.agent.Karabiner-Console-User-Server-v3"
    "org.pqrs.service.agent.Karabiner-Console-User-Server"
    "org.pqrs.karabiner.karabiner_console_user_server"
  )

  for service in "${candidates[@]}"; do
    if launchctl print "gui/${uid}/${service}" >/dev/null 2>&1; then
      launchctl kickstart -k "gui/${uid}/${service}"
      echo "Restart Karabiner service ${service}"
      return 0
    fi
  done

  echo "Karabiner-Elements service not found, skip restarting it"
  return 0
}

# Oh my zsh (environment specific)
OH_MY_ZSH_LOCATION_IN_PROJECT="${REPOSITORY_PATH}/Shell/oh-my-zsh"
ZSH_CONFIG_FILE="${OH_MY_ZSH_LOCATION_IN_PROJECT}/${ENVIRONMENT}/.zshrc"

echo "Environment: ${ENVIRONMENT}"

if [ -f "$ZSH_CONFIG_FILE" ]; then
  cp -f "$ZSH_CONFIG_FILE" ~/.zshrc
  echo "Load ~/.zshrc from ${ZSH_CONFIG_FILE}"
else
  echo "Warning: ${ZSH_CONFIG_FILE} not found, skip updating ~/.zshrc"
  echo "         Available environments:"
  if [ -d "$OH_MY_ZSH_LOCATION_IN_PROJECT" ]; then
    for dir in "$OH_MY_ZSH_LOCATION_IN_PROJECT"/*(N/); do
      echo "           - $(basename "$dir")"
    done
  fi
fi

# Karabiner-Elements (shared by all environments)
ln -snf "${REPOSITORY_PATH}/Karabiner/karabiner" ~/.config/karabiner
restart_karabiner_console_user_server

# Hammerspoon (shared by all environments)
ln -snf "${REPOSITORY_PATH}/Hammerspoon/.hammerspoon" ~/.hammerspoon
restart_app "Hammerspoon"

echo "Back to ${CURRENT_PATH}"
cd "$CURRENT_PATH"