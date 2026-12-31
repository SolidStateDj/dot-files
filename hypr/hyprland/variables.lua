-------------------
---- VARIABLES ----
-------------------

---- PROGRAMS -----
EDITOR = "nvim"
BROWSER = "firefox"
BROWSER_PRIVATE = "firefox --private"
TERMINAL = "kitty"
FILE_MANAGER = "thunar"
LAUNCHER = "fuzzel"
MENU = "hyprlauncher"
DISCORD_CLIENT = "sunbird"
DISCORD_CLASS = "com[.]discord[.]libdiscord"
EMAIL_CLIENT = "thunderbird"

---- DIRECTORIES ------
HOME_PATH = os.getenv("HOME")
WORK_PATH = HOME_PATH .. "/Code/Work/fsl_libs/"
CONFIG_PATH = os.getenv("XDG_CONFIG_HOME") or HOME_PATH .. "/.config"

-- SCRIPTS
HYPR_TASK = "lua '" .. CONFIG_PATH:gsub("'", "'\\''") .. "/hypr/hyprland/tasks.lua' "
