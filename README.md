# Project Aethera

Aethera is a 2D platform bullet-hell like, game based with music
Inspired by JS&B and Afterbeat.

## Controls

- The default dash mode is Shift (or X on a gamepad). To use double-tap on the jump key instead, import `objects.core.Player.DashMode` and call `player.setDashMode(DashMode.DOUBLE_TAP_JUMP)` after creating the player. `DashMode.SHIFT` selects the default mode.
- Double-tap uses the same keys as jump and must happen within 0.3 seconds. The dash follows the player's current horizontal direction (or the last direction moved).