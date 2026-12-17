#if debug
package states;

// import flixel.util.FlxColor;
// import flixel.FlxG;
// import objects.core.Terminal;
import states.substates.PausedSubstate;
import flixel.FlxState;

class DebugState extends FlxState
{
    override function create()
    {
        openSubState(new PausedSubstate());
        super.create();
    }
    
    override function update(elapsed:Float)
    {
        super.update(elapsed);
    }
}
#end
