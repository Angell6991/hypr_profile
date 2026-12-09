-------------------- Notification system info --------------------

hl.bind("SUPER + z", function()

    ---------------- Import and execute scripts ----------------

    local proceso_python = io.popen("python ~/.config/mako/scripts/INA219_Battery_RP5.py", "r")
    local proceso_bash   = io.popen("bash ~/.config/mako/scripts/info_system_rp5.sh", "r")

    -------------------- Read system info --------------------

    local salida_python = proceso_python:read("*a")
    local salida_bash   = proceso_bash:read("*a")

    proceso_python:close()
    proceso_bash:close()

    -------------------- Create system info text --------------------

    local view_text = "󰂀  " .. salida_python .. salida_bash

    -------------------- System info notification --------------------

    hl.notification.create({
        text        = view_text:gsub("%s+$", ""),
        duration    = 10000,
        color       = "rgb(226,226,226)",
        font_size   = 16,
    })

end)


