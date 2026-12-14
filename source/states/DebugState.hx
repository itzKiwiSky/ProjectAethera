#if debug
package states;

import flixel.util.FlxColor;
import flixel.FlxG;
import objects.core.Terminal;
import flixel.FlxState;

class DebugState extends FlxState
{
    var terminal:Terminal;
    
    override function create()
    {
        terminal = new Terminal(FlxG.width, FlxG.height, "assets/embed/fonts/firacode_regular.ttf", 24);
        add(terminal);
        
        terminal.setCursorColor(FlxColor.LIME);
        terminal.drawBox(FrameStyle.DOUBLE, 0, 0, 20, 5);
        terminal.print("Hello", 2, 2);
        
        super.create();
    }
    
    override function update(elapsed:Float)
    {
        super.update(elapsed);
    }
}
#end
