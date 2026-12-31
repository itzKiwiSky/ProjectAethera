package states.substates;

import core.Global;
import flixel.util.FlxGradient;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.text.FlxText;
import flixel.FlxSprite;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.FlxG;
import flixel.util.FlxColor;
import flixel.FlxCamera;
import flixel.FlxSubState;
import states.MainMenuState;
import states.PlayState;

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
    
    var elements:FlxTypedGroup<FlxText>;
    var options:Array<OptionElement>;
    
    var selector:FlxSprite;
    
    var selectedIndex:Int = 0;
    
    var canSelect:Bool = false;
    
    var bgSprite:FlxSprite;
    
    override function create()
    {
        subCamera = new FlxCamera();
        subCamera.bgColor = FlxColor.TRANSPARENT; // Optional semi-transparent background
        FlxG.cameras.add(subCamera, false);
        
        bgSprite = new FlxSprite();
        if (FlxG.bitmap.checkCache("1x1px"))
            bgSprite.loadGraphic(FlxG.bitmap.get("1x1px"));
        else
            bgSprite.makeGraphic(1, 1, FlxColor.WHITE, false, "1x1px");
        bgSprite.setGraphicSize(FlxG.width, FlxG.height);
        bgSprite.updateHitbox();
        bgSprite.screenCenter();
        bgSprite.color = FlxColor.BLACK;
        bgSprite.alpha = 0;
        add(bgSprite);
        
        elements = new FlxTypedGroup<FlxText>();
        add(elements);
        
        options = [
            createElement("Resume", () -> closeMenu()),
            createElement("Restart level", callRestart),
            createElement("Back to level select", () -> returnToMenu(true)),
            createElement("Back to main menu", () -> returnToMenu(false)),
        ];
        
        var startY:Float = 110;
        var idx:Int = 0;
        var lastHeight:Int = 0;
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
            text.cameras = [subCamera];
            lastHeight = Std.int(text.height + fontSize + 4);
            idx++;
            elements.add(text);
        }
        
        selector = FlxGradient.createGradientFlxSprite(512, lastHeight, [FlxColor.PURPLE, FlxColor.TRANSPARENT], 1, 0);
        selector.blend = ADD;
        selector.updateHitbox();
        selector.cameras = [subCamera];
        
        add(selector);
        
        openTransition();
    }
    
    function openTransition()
    {
        posTextX = -256;
        FlxTween.num(posTextX, 40, 0.65, {
            ease: FlxEase.backOut,
            onComplete: (_) -> canSelect = true,
        }, (n:Float) ->
            {
                posTextX = n;
            });
        FlxTween.tween(selector, {alpha: 1}, 0.65, {
            ease: FlxEase.sineIn
        });
        
        FlxTween.num(0, 0.5, 0.65, null, (n:Float) -> bgSprite.alpha = n);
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
            
        FlxTween.tween(selector, {alpha: 0}, 0.4, {
            ease: FlxEase.sineIn
        });
        
        FlxTween.num(0.5, 0, 0.65, null, (n:Float) -> bgSprite.alpha = n);
    }
    
    function closeMenu()
    {
        canSelect = false;
        FlxG.cameras.remove(subCamera, true);
        closeTransition();
    }
    
    override function update(elapsed:Float)
    {
        super.update(elapsed);
        for (text in elements)
            text.x = posTextX;
            
        var selectedText:FlxText = elements.members[selectedIndex];
        var targetY:Float = selectedText.y + (selectedText.height - selector.height) * 0.5;
        selector.y += (targetY - selector.y) * 0.06;
        
        if (!canSelect)
            return;
            
        if (FlxG.keys.anyJustPressed([DOWN, S]))
            selectDown();
        if (FlxG.keys.anyJustPressed([UP, W]))
            selectUp();
        if (FlxG.keys.justPressed.ENTER)
        {
            var action:Void->Void = options[selectedIndex].action;
            if (action != null)
                action();
        }
        if (FlxG.keys.justPressed.ESCAPE)
            closeMenu();
    }
    
    inline function selectUp():Void
    {
        if (selectedIndex <= 0)
            return;
            
        selectedIndex--;
    }
    
    inline function selectDown():Void
    {
        if (selectedIndex < 0 || selectedIndex >= elements.members.length - 1)
            return;
            
        selectedIndex++;
    }
    
    function callRestart()
    {
        closeMenu();
        PlayState.needRestart = true;
    }
    
    function returnToMenu(openLevelSelect:Bool):Void
    {
        canSelect = false;
        Global.fadeInMenuAudio(0.4);
        subCamera.fade(FlxColor.BLACK, 0.4, false, () -> FlxG.switchState(() -> new MainMenuState(openLevelSelect)));
    }
    
    inline function createElement(name:String, action:Void->Void):OptionElement
        return {
            title: name,
            action: action,
        }
}
