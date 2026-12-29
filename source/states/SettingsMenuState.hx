package states;

import flixel.FlxSprite;
import flixel.util.FlxColor;
import flixel.FlxState;

class SettingsMenuState extends FlxState
{
    var isSelectingCategory:Bool = false;
    
    override function create()
    {
        super.create();
    }
    
    override function update(elapsed:Float)
    {
        super.update(elapsed);
    }
    
    function createSeparator(colors:Array<FlxColor>):FlxSprite
    {
        var spr:FlxSprite = new FlxSprite();
        spr.makeGraphic(512, 5, FlxColor.TRANSPARENT);
        spr.updateHitbox();
        
        return spr;
    }
}
