# SCons profile for Squeezeworks' export templates (Godot 4.8-stable).
# Drafted by audit_project.py from the project's contents. Every switched-off line says why;
# if the game starts using that feature, switch it back on and regenerate the build profile.
# Option names are checked against the pinned Godot source by check_options.py.

target = "template_release"
production = "yes"  # Static C++ runtime, no debug symbols.
optimize = "size_extra"  # -Os / /O1, no forced inlining. ("size" on versions without size_extra)
# lto=full, d3d12=no and metal=no are passed on the command line by build-template.sh: a profile
# file can't set them reliably (see the playbook's gotchas).
deprecated = "no"  # No compatibility shims for removed APIs.

opengl3 = "yes"  # Compatibility renderer (OpenGL)
vulkan = "no"  # Compatibility renderer only
angle = "no"  # needs a prebuilt third-party SDK; native GL is used

disable_physics_2d = "yes"  # 2D physics not used
disable_physics_3d = "yes"  # 3D physics not used
disable_navigation_2d = "yes"  # 2D navigation not used
disable_navigation_3d = "yes"  # 3D navigation not used
disable_xr = "yes"  # XR not used
# disable_advanced_gui = "yes"  # CANDIDATE: no advanced controls named in the project; try "yes", then test every menu, dialog and text field
minizip = "no"  # no run-time ZIP/PCK packs (data is embedded)
accesskit = "no"  # screen-reader bridge; needs a prebuilt SDK. Turn on (and pin the SDK) if accessibility matters
sdl = "no"  # no gamepad input

modules_enabled_by_default = "no"  # Start from nothing; add what the game needs.
module_freetype_enabled = "yes"  # font rasterising; any text needs it
module_gdscript_enabled = "yes"  # GDScript
module_svg_enabled = "yes"  # the default theme's icons are SVGs rendered at run time (~140 KB)
module_text_server_fb_enabled = "yes"  # simple text layout, no HarfBuzz/ICU

# Linux
x11 = "yes"
wayland = "yes"  # native Wayland
libdecor = "yes"
dbus = "yes"  # dark-mode/portal/screensaver support through D-Bus (libdbus loads at run time; costs nothing to build)
speechd = "no"  # no TTS
fontconfig = "no"  # no system fonts
udev = "no"  # no gamepad hotplug needed
alsa = "no"  # no audio: the engine falls back to a dummy driver
pulseaudio = "no"  # no audio

# Windows
# NOT IN THIS GODOT VERSION: winrt = "no"  # only used for Windows text-to-speech

# Web
javascript_eval = "no"  # the game never calls JavaScriptBridge.eval()
