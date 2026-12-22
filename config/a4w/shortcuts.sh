#!/bin/bash
# Lists the keyboard shortcuts in a searchable menu (SUPER+/).
# Shows every bind in ~/.config/hypr/hyprland.lua that has a description.
hyprctl binds -j | jq -r '
  def held(bit): (.modmask / bit | floor) % 2 == 1; # modmask bits: 1 SHIFT, 4 CTRL, 8 ALT, 64 SUPER
  .[] | select(.has_description)
  | (if .key == "SUPER_L" then "Tap SUPER" else
      [(if held(64) then "SUPER" else empty end), (if held(4) then "CTRL" else empty end),
       (if held(8) then "ALT" else empty end), (if held(1) then "SHIFT" else empty end),
       ({slash: "/", tab: "Tab"}[.key] // .key)] | join(" + ")
    end) + "   " + .description' | noctalia dmenu -p "Keyboard shortcuts" >/dev/null
