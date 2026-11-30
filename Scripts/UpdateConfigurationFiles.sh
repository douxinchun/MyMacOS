#!/bin/zsh

# The script updates the configuration files in the repository with the
# configuration files in the user's home directory.
#
# Usage:
#   ./Scripts/UpdateConfigurationFiles.sh [--env <environment>]
#
#   --env <environment>  Which machine environment's configuration to update.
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
  echo "                       Updates Shell/oh-my-zsh/<environment>/.zshrc"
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
cd "$SCRIPT_PATH"
REPOSITORY_PATH=$(git rev-parse --show-toplevel)

OH_MY_ZSH_LOCATION_IN_PROJECT="${REPOSITORY_PATH}/Shell/oh-my-zsh"
ZSH_CONFIG_FILE="${OH_MY_ZSH_LOCATION_IN_PROJECT}/${ENVIRONMENT}/.zshrc"

echo "Environment: ${ENVIRONMENT}"
echo "Repository: ${REPOSITORY_PATH}"

if [ ! -f ~/.zshrc ]; then
  echo "Error: ~/.zshrc not found, nothing to update"
  cd "$CURRENT_PATH"
  exit 1
fi

mkdir -p "$(dirname "$ZSH_CONFIG_FILE")"
cp -f ~/.zshrc "$ZSH_CONFIG_FILE"
echo "Update ${ZSH_CONFIG_FILE} from ~/.zshrc"

cd "$CURRENT_PATH"