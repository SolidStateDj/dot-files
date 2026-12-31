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
EMAIL_CLIENT = "thunderbird"

---- DIRECTORIES ------
HOME_PATH = os.getenv("HOME")
WORK_PATH = os.getenv("HOME") .. "/Code/Work/fsl_libs/"
CODE_PATH = os.getenv("HOME") .. "/Code/"
CONFIG_PATH = (os.getenv("XDG_CONFIG_HOME")) or (os.getenv("HOME") .. "/.config")
CACHE_PATH = (os.getenv("XDG_CACHE_HOME")) or (os.getenv("HOME") .. "/.cache")

-- SCRIPTS
HYPR_TASK = "lua '" .. CONFIG_PATH:gsub("'", "'\\''") .. "/hypr/hyprland/tasks.lua' "
