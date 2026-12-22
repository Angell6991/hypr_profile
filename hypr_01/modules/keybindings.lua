-----------------------------------------------------------
--------------------- KEYBINDINGS -------------------------
-----------------------------------------------------------
local   mod_01  =   "SUPER"
local   mod_02  =   "CTRL" 
local   mod_03  =   "SHIFT"

local   bind_simple =   {

    -------------------------apps------------------------------
    { "Return", "kitty" },
    { "space",  "fuzzel" },
 
    ---------------------suspend_system------------------------
    { "f1", "~/.config/hypr/eww/widget_lock/lock.sh"},
    
    ---------------------capturas_de_pantalla------------------
    { "f2", "~/.config/mako/scripts/full_screenshot.sh" },
    -- descarga grim y slurp con sudo pacman -S grim slurp
    
    -----------------------grabar_pantalla---------------------
    { "f3", "~/.config/mako/scripts/video_init.sh" },
    -- descarga: sudo pacman -S wf-recorder

    ------------------scan_color_hexadecimal-------------------
    { "f4", "hyprpicker -a" },

    ------------------------Audio_config-----------------------
    { "f5", "~/.config/mako/scripts/volume_02.sh" },
    { "f6", "~/.config/mako/scripts/volume_01.sh" },
    { "f7", "~/.config/mako/scripts/pause_audio.sh" },

    ---------------------- KANATA -----------------------------
    { "f8", "~/.config/mako/scripts/kanata_init.sh" },

}

local bind_no_simple    =   {

    { "q",  "command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'" },
    { "l",  "~/.eww/target/release/eww -c ~/.config/hypr/eww/widget_power_menu open bar-window" },

    ---------------------suspend_system------------------------
    { "f1", "hyprlock & sleep 2 && systemctl suspend" },

    ---------------------capturas_de_pantalla------------------
    { "f2", "~/.config/mako/scripts/screenshot_of_a_section.sh" },
    
    ------------------zbarimg_for_scan_QR----------------------
    { "f4", "~/.config/mako/scripts/zbar_QR.sh" },
    
    ------------------control_brillo_pantalla------------------
    { "f5", "~/.config/mako/scripts/brightness_02.sh" }, 
    { "f6", "~/.config/mako/scripts/brightness_01.sh" },

    ------------------------Audio_config-----------------------
    { "f7", "~/.config/mako/scripts/volume_03.sh" },
   
}

local bluetooth =   {
    -- install: sudo pacman -S wev
    { "XF86AudioPlay",  "~/.config/mako/scripts/pause_audio.sh" },
    { "XF86AudioPause", "~/.config/mako/scripts/pause_audio.sh" },
    { "XF86AudioNext",  "hyprlock" },
    { "XF86AudioPrev",  "~/.config/mako/scripts/volume_03.sh" },
}

for i   =   1,  #bind_simple    do
    hl.bind(mod_01 .. "+" .. bind_simple[i][1] , hl.dsp.exec_cmd(bind_simple[i][2]))
end

for i   =   1,  #bind_no_simple    do
    hl.bind(mod_01 .. "+" .. mod_02 .. "+" .. bind_no_simple[i][1] , hl.dsp.exec_cmd(bind_no_simple[i][2]))
end

for i   =   1,  #bluetooth    do
    hl.bind(bluetooth[i][1] , hl.dsp.exec_cmd(bluetooth[i][2]))
end

----------------cambio_entre_tipo_de_ventanas--------------
hl.bind(mod_01 .. "+" .. mod_02  ..  " + f ", hl.dsp.window.fullscreen(({ action = "toggle" })))
hl.bind(mod_01 .. " + f ", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod_01 .. " + p ", hl.dsp.window.pseudo())
hl.bind(mod_01 .. " + BackSpace ", hl.dsp.window.close())


-----------------------------------------------------------
------------- Mover_el_foco_de_las_ventanas ---------------
-----------------------------------------------------------
local   dir   =   { "left", "right", "up", "down" }

for i   =   1,  #dir    do
   
    -- mover el foco de la ventana
    hl.bind(mod_01 .. "+" .. dir[i], function ()
        local w = hl.get_active_window()    -- get_active_window devuelve la ventana actual
        
        -- Evita errores cuando no hay ventana activa
        if not w then
            return
        end

        local state = w.floating and "FLOAT" or "TILING"  -- revisa si es float o tiling

        if  state   ==  "FLOAT" then
            hl.dispatch(hl.dsp.focus({ direction = dir[i] }))
            hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top" }))
        else
            hl.dispatch(hl.dsp.focus({ direction = dir[i] }))
        end
    end)
    
end


-----------------------------------------------------------
------- Mover_ventanas_y_Redimensionar_ventanas -----------
-----------------------------------------------------------
local    dir_resize  =   { "l", "j", "i", "k" }

local   setting_window   =   {
        { "right",  { x = 50,   y = 0,   relative = true } },
        { "left",   { x = -50,  y = 0,   relative = true } },
        { "up",     { x = 0,    y = -50, relative = true } },
        { "down",   { x = 0,    y = 50,  relative = true } },
    }

for i = 1, #setting_window do
    
    -- Redimensionar_ventanas
    hl.bind(
        mod_01 .. "+" .. dir_resize[i], 
        hl.dsp.window.resize( setting_window[i][2] )
    )

    -- Mover_ventanas
    hl.bind(mod_01 .. "+" .. mod_03 .. "+" .. setting_window[i][1], function ()
        local w = hl.get_active_window()    -- get_active_window devuelve la ventana actual
        
        -- Evita errores cuando no hay ventana activa
        if not w then
            return
        end
       
        local state = w.floating and "FLOAT" or "TILING"  -- revisa si es float o tiling
        if  state   ==  "FLOAT" then
            hl.dispatch(hl.dsp.window.move( setting_window[i][2] ))
        else
            hl.dispatch(hl.dsp.window.move({ direction = setting_window[i][1] }))
        end

    end )

end


-----------------------------------------------------------
------------------ Submap_setting -------------------------
-----------------------------------------------------------
hl.bind(mod_01 .. "+ s", function ()
    
    -- activa el submap
    hl.dispatch(hl.dsp.submap("setting"))
    
    -- notifica init submap
    hl.notification.create({
        text        =   "  setting",
        duration    =   1500,   -- 1.5 segundo
        color       =   "rgb(226,226,226)",
        font_size   =   18,
    })

end)

----------------------def submap --------------------------
hl.define_submap("setting", function()
  
    -- cambiar wallpaper
    hl.bind("w", hl.dsp.exec_cmd("~/.config/hypr/random_imagen.sh"))

    -- salir manualmente
    hl.bind("escape", function ()
       
        -- activar la salida del submap
        hl.dispatch(hl.dsp.submap("reset"))
        
        -- notifica exit submap
        hl.notification.create({
            text        =   "  exit",
            duration    =   1500,   -- 1.5 segundo
            color       =   "rgb(226,226,226)",
            font_size   =   18,
        })

    end) 

end)


-----------------------------------------------------------
-------------- Moverse_entre_los_workspaces ---------------
-------------- Mover_ventana_a_un_workspace ---------------
------ Mover_ventana_a_un_workspace_sin_cambiar_foco ------
-----------------------------------------------------------
local   workspaces =   {1, 2, 3, 4} 

for i = 1, #workspaces do
    hl.bind(mod_01 .. "+" .. workspaces[i], hl.dsp.focus({ workspace = workspaces[i] }))
    hl.bind(mod_01 .. "+" .. mod_02 .. "+" .. workspaces[i], hl.dsp.window.move({ workspace = workspaces[i] }))
    hl.bind(mod_02 .. "+" .. mod_03 .. "+" .. workspaces[i], hl.dsp.window.move({ workspace = workspaces[i], follow = false }))
end


------------Mover_el_foco_entre_workspace_activos----------
local focus_workspaces  =   {
    {"up",   "e-1"}, {"down",   "e+1"},
    {"left", "e-1"}, {"right",  "e+1"},
}

for i   =   1,  #focus_workspaces    do
    hl.bind(
        mod_01 .. "+" .. mod_02 .. "+" .. focus_workspaces[i][1], 
        hl.dsp.focus({ workspace = focus_workspaces[i][2] })
    )
end

-----------mover_entre_workspaces_con_mause_touchpad-------
hl.bind(mod_01 .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod_01 .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-----------mover_ventanas_con_el_mause_touchpad------------
hl.bind(mod_01 .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mod_01 .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

------------- alternar foco entre float an tiling ---------
hl.bind(mod_01 .. "+ tab", function ()
    local w = hl.get_active_window()    -- get_active_window devuelve la ventana actual
    
    -- Evita errores cuando no hay ventana activa
    if not w then
        return
    end

    local state = w.floating and "FLOAT" or "TILING"  -- revisa si es float o tiling

    if state    ==  "FLOAT" then
        hl.dispatch(hl.dsp.window.cycle_next({tiled=true}))
    elseif  state ==    "TILING"    then
        hl.dispatch(hl.dsp.window.cycle_next({floating=true}))
    else
        
    end
end)

-------------- alternar layouts en workspace -----------
hl.bind(mod_01 .. " + w", function()
    local   layouts   =   { "scrolling", "master", "dwindle" }
    local   layout    =   hl.get_active_workspace().tiled_layout    -- devuelve el layout del workspace actual
    local   id        =   hl.get_active_workspace().id              -- devuelve el number del workspace actual

    for i   =   1,  #layouts do
        if layout   ==  layouts[i] then
            hl.workspace_rule({ 
                workspace   =   id, 
                layout      =   layouts[(i % #layouts) + 1],
            })
        end
    end

end)


-------------------- Notification system info --------------------
hl.bind(mod_01 .. "+" .. "z", function()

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

