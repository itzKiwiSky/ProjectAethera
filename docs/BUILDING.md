# Building

Project Aethera is powered with HaxeFlixel and Haxe


## Pre-requisites

### Universal

- Haxe 4.3.7
- Git

### Windows

- MSVC build Tools v143
- Windows 10/11 SDK

> note: HTML5 Builds work out-of-box, no need to install any extra dependencies, except for native builds like Windows, MAC or Linux.

## Libraries

- `flixel`
    - `flixel-addons`
    - `flixel-waveform` (is used internally)
- `actuate`
- `echo`
    - `vector-math`
    - `hxmath`
- `hxdiscord_rpc`
- `hxcpp-debug-server` (only for debug)

After installing `flixel` and its components (`lime` and `openfl`) run the following commands
`haxelib run lime setup flixel`

after this you can run the command to build for a target
`lime build <target>` (recommended HTML5)