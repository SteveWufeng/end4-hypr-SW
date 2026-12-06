-- This file will not be overwritten across dots-hyprland updates.
-- The file name is for the sake of organization and does not matter

hl.bind("CTRL+SUPER+ALT+Slash", hl.dsp.exec_cmd("xdg-open ~/.config/hypr/custom/keybinds.lua"), {description = "Edit user keybinds"} )

hl.bind("SUPER + F7", hl.dsp.exec_cmd("$HOME/.config/hypr/custom/scripts/cycle-display.sh"),
    { description = "Display: Cycle internal / both / external" })

-- Suppress the tap-Super overview when any other input happens while Super is held.
-- Hyprland's lua API forbids `catchall` outside submaps (upstream dots-hyprland uses
-- `binditn = SUPER, catchall, ...`), so any key pressed with Super held is handled via
-- the input.keyboard.key event, and mouse buttons via explicit bindings.
local searchInterrupt = hl.dsp.global("quickshell:searchToggleReleaseInterrupt")

for _, btn in ipairs({ 272, 273, 274, 275 }) do
    hl.bind("SUPER + mouse:" .. btn, searchInterrupt, { mouse = true, non_consuming = true })
end
hl.bind("CTRL + SUPER_L", searchInterrupt, { non_consuming = true })
hl.bind("CTRL + SUPER_R", searchInterrupt, { non_consuming = true })

-- XKB keycodes 133/134 = Super_L/Super_R (libinput keycode + 8)
hl.on("input.keyboard.key", function(keycode, _, _)
    if keycode == 133 or keycode == 134 then
        return
    end
    if hl.is_key_down(133) or hl.is_key_down(134) then
        hl.dispatch(searchInterrupt)
    end
end)
