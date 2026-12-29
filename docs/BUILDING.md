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

## Global HXCPP fork

The CodenameCrew HXCPP fork adds per-group C++ compile progress. The following setup makes it the global HXCPP development version, so projects using the global Haxelib repository will use the fork. It leaves the previously installed official HXCPP version in place, but changes which version Haxelib resolves globally.

Run these commands in PowerShell:

```powershell
$globalRepo = (haxelib --global config).Trim()
$forkPath = Join-Path $globalRepo 'hxcpp-codename'

git clone https://github.com/CodenameCrew/cne-hxcpp $forkPath
haxelib --global dev hxcpp $forkPath

Push-Location (Join-Path $forkPath 'tools\hxcpp')
haxe compile.hxml
Pop-Location

haxelib --global run lime rebuild hxcpp
```

The clone is stored beside the global Haxelib libraries, and `haxelib --global dev` activates it without replacing the existing official HXCPP checkout. To update the fork later, run `git -C $forkPath pull`, then re-run the `haxe compile.hxml` and Lime rebuild steps.

To verify the active global version:

```powershell
haxelib --global path hxcpp
git -C (haxelib --global libpath hxcpp) remote get-url origin
```

The HXCPP path should end in `hxcpp-codename`, and the remote should be `https://github.com/CodenameCrew/cne-hxcpp`.

This is a global setting: it affects other projects on this machine that use the global Haxelib repository. A project with its own local `.haxelib` repository or its own `haxelib dev hxcpp` setting can resolve a different HXCPP and will need to be configured separately.

After installing `flixel` and its components (`lime` and `openfl`) run the following commands
`haxelib run lime setup flixel`

after this you can run the command to build for a target
`lime build <target>` (recommended HTML5)