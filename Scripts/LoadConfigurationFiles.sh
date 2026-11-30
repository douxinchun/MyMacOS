#!/bin/zsh

# The script loads the configuration files from the repository to the user's home directory.
CURRENT_PATH=$(pwd)
SCRIPT_PATH=$(dirname "$0")
echo "Move to ${SCRIPT_PATH}"
cd $SCRIPT_PATH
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

# Oh my zsh
OH_MY_ZSH_LOCATION_IN_PROJECT="${REPOSITORY_PATH}/Shell/oh-my-zsh"
cp -f "${OH_MY_ZSH_LOCATION_IN_PROJECT}/.zshrc" ~/.zshrc

# Karabiner-Elements
ln -snf "${REPOSITORY_PATH}/Karabiner/karabiner" ~/.config/karabiner
restart_karabiner_console_user_server

# Hammerspoon
ln -snf "${REPOSITORY_PATH}/Hammerspoon/.hammerspoon" ~/.hammerspoon
restart_app "Hammerspoon"

echo "Back to ${CURRENT_PATH}"
cd $CURRENT_PATH