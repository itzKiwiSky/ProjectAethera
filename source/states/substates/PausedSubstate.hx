package states.substates;

import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.text.FlxText;
import flixel.FlxSprite;
import flixel.group.FlxGroup.FlxTypedGroup;
import objects.core.Terminal;
import flixel.FlxG;
import flixel.util.FlxColor;
import flixel.FlxCamera;
import flixel.FlxSubState;

typedef OptionElement =
{
    var title:String;
    var action:Void->Void;
}

class PausedSubstate extends FlxSubState
{
    public var subCamera:FlxCamera;
    
    var idx:Int = 0;
    var posTextX:Float = -256;
    
    var elements:FlxTypedGroup<FlxSprite>;
    var options:Array<OptionElement> = [
        createElement("Resume", () -> {}),
        createElement("Restart level", () -> {}),
        createElement("back to level select", () -> {}),
        createElement("back to main menu", () -> {}),
    ];
    
    var selectedIndex:Int = 0;
    
    override function create()
    {
        subCamera = new FlxCamera();
        subCamera.bgColor = FlxColor.TRANSPARENT; // Optional semi-transparent background
        FlxG.cameras.add(subCamera, false);
        
        elements = new FlxTypedGroup<FlxSprite>();
        add(elements);
        
        var startY:Float = 80;
        var idx:Int = 0;
        for (element in options)
        {
            final fontSize:Int = 32;
            var text:FlxText = new FlxText();
            text.font = "assets/embed/fonts/nexa_light.otf";
            text.size = fontSize;
            text.text = element.title;
            text.updateHitbox();
            text.x = posTextX;
            text.y = startY + (text.height + fontSize + 4) * idx;
            idx++;
            elements.add(text);
        }
        
        openTransition();
    }
    
    function openTransition()
    {
        posTextX = -256;
        FlxTween.num(posTextX, 40, 0.65, {
            ease: FlxEase.backOut,
        }, (n:Float) ->
            {
                posTextX = n;
            });
    }
    
    function closeTransition()
    {
        FlxTween.num(posTextX, -276, 0.4, {
            ease: FlxEase.backIn,
            onComplete: (_:FlxTween) -> close(),
        }, (n:Float) ->
            {
                posTextX = n;
            });
    }
    
    override function update(elapsed:Float)
    {
        super.update(elapsed);
        for (text in elements)
            text.x = posTextX;
    }
    
    inline function createElement(name:String, action:Void->Void):OptionElement
        return {
            title: name,
            action: action,
        }
}
