package states.debug;

import core.Sequencer;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup.FlxTypedSpriteGroup;
import flixel.util.FlxColor;
import flixel.FlxG;
import objects.core.Terminal;
import flixel.FlxState;

class DebugState extends FlxState
{
    var terminal:Terminal;
    
    override function create()
    {
        super.create();
    }
    
    override function update(elapsed:Float)
    {
        super.update(elapsed);
    }
}

class LevelEndingAnimatedSprite extends FlxTypedSpriteGroup<FlxSprite>
{
    var seq:Sequencer;
    
    public function new()
    {
        super();
        seq = new Sequencer();
    }
    
    override function update(elapsed:Float)
    {
        super.update(elapsed);
        seq.update(elapsed);
    }
}
