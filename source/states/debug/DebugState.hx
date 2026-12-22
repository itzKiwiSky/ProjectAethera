package states.debug;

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
    
    override function create()
    {
        stats = new LevelStatsDisplay();
        add(stats);
        
        super.create();
    }
    
    override function update(elapsed:Float)
    {
        super.update(elapsed);
    }
}
