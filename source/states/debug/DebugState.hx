package states.debug;

import flixel.util.FlxTimer;
import objects.core.LevelDisplayName;
import objects.core.LevelStatsDisplay;
import core.Sequencer;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup.FlxTypedSpriteGroup;
import flixel.util.FlxColor;
import flixel.FlxG;
import objects.core.Terminal;
import flixel.FlxState;

class DebugState extends FlxState
{
    var stats:LevelStatsDisplay;
    var name:LevelDisplayName;
    
    override function create()
    {
        // stats = new LevelStatsDisplay();
        // add(stats);
        
        name = new LevelDisplayName("Legacy", "Danimal Cannon & Zed");
        add(name);
        
        name.play(() -> FlxTimer.wait(2, () -> name.close(() -> name.kill())));
        
        super.create();
    }
    
    override function update(elapsed:Float)
    {
        super.update(elapsed);
    }
}
