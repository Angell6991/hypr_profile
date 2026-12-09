-- ########################################################### --
-- ########################################################### --
-- ###                                                     ### --
-- ###      _   _                  _                 _     ### --
-- ###     | | | |_   _ _ __  _ __| | __ _ _ __   __| |    ### --
-- ###     | |_| | | | | '_ \| '__| |/ _` | '_ \ / _` |    ### --
-- ###     |  _  | |_| | |_) | |  | | (_| | | | | (_| |    ### --
-- ###     |_| |_|\__, | .__/|_|  |_|\__,_|_| |_|\__,_|    ### --
-- ###            |___/|_|                                 ### --
-- ###                                                     ### --
-- ########################################################### --
-- ###----------------- hyprland_config -------------------### --
-- ########################################################### --

local   dir_modules =   {
    "modules.autostart",
    "modules.keybindings",
    "modules.input",
    "modules.monitors",
    "modules.look",
    "modules.windows_workspaces_rules",
    "modules.animations",
}

for i   =   1,  #dir_modules    do
    require(dir_modules[i])
end


--------------- notify new window open -----------------
-- require("external_functions.texting")
require("external_functions.info_system")


