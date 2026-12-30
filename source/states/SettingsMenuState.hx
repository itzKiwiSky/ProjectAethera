package states;

import flixel.group.FlxSpriteGroup.FlxTypedSpriteGroup;
import flixel.group.FlxGroup.FlxTypedGroup;
import core.Global;
import core.Global.GlobalMixer;
import flixel.FlxG;
import flixel.graphics.frames.FlxAtlasFrames;
import flixel.text.FlxText;
import flixel.FlxSprite;
import flixel.util.FlxColor;
import flixel.FlxState;

enum SelectionMenu
{
    CATEGORY;
    OPTIONS;
}

class SettingsMenuState extends FlxState
{
    var isSelectingCategory:Bool = false;
    
    var frameDeco:FlxSprite;
    var decoText:FlxSprite;
    var titleText:FlxText;
    var sepDeco:FlxSprite;
    var selectSprite:FlxSprite;
    
    var categoryOptionsName:Array<String> = ["Video", "Audio", "Gameplay"];
    var categoryOptions:FlxTypedGroup<FlxText>;
    
    var optionsList:FlxTypedGroup<FlxText>;
    
    var currentSelectionMenu:SelectionMenu = CATEGORY;
    var currentCategoryItem:Int = 0;
    var currentOptionItem:Int = 0;
    
    override public function create():Void
    {
        super.create();
        bgColor = 0xFF000000;
        
        frameDeco = new FlxSprite(-26, -14);
        frameDeco.loadGraphic("assets/images/menu/shared/deco_frame.png");
        frameDeco.setPosition(-26, -14);
        
        decoText = new FlxSprite(54, 16);
        decoText.makeGraphic(1, 1, 0xFFFFFFFF);
        decoText.scale.set(32, 32);
        decoText.updateHitbox();
        decoText.angle = 45;
        decoText.setPosition(54, 16);
        
        titleText = new FlxText();
        titleText.font = Global.NEXA_BOLD;
        titleText.size = 36;
        titleText.text = "Settings";
        titleText.fieldWidth = 200;
        titleText.color = 0xFFFFFFFF;
        titleText.updateHitbox();
        titleText.setPosition(decoText.x + 59, decoText.y - 5);
        
        sepDeco = new FlxSprite(145, 331);
        sepDeco.frames = FlxAtlasFrames.fromSparrow("assets/images/menu/levelend/separators.png", "assets/images/menu/levelend/separators.xml");
        sepDeco.animation.addByNames("lil_deco", ["lil_deco"], 12, true);
        sepDeco.animation.addByNames("separator", ["separator"], 12, true);
        sepDeco.animation.play("separator");
        sepDeco.scale.set(0.95, 0.95);
        sepDeco.updateHitbox();
        sepDeco.angle = 90;
        sepDeco.setPosition(145, 331);
        
        selectSprite = new FlxSprite();
        if (FlxG.bitmap.checkCache("1x1px"))
            selectSprite.loadGraphic(FlxG.bitmap.get("1x1px"));
        else
            selectSprite.makeGraphic(1, 1, FlxColor.WHITE, false, "1x1px");
            
        add(selectSprite);
        
        categoryOptions = new FlxTypedGroup<FlxText>();
        
        final startY:Float = 128;
        final fontSize:Int = 40;
        
        var lastLength:Float = 0;
        
        for (i in 0...categoryOptionsName.length)
        {
            var item:String = categoryOptionsName[i];
            var text:FlxText = new FlxText();
            text.font = Global.NEXA_BOLD;
            text.size = fontSize;
            text.text = item;
            text.updateHitbox();
            text.x = 64;
            text.y = startY + (text.height + fontSize + 4) * i;
            
            if (text.width > lastLength)
                lastLength = text.width;
                
            categoryOptions.add(text);
        }
        
        selectSprite.setGraphicSize(lastLength + 32, categoryOptions.members[0].height + 8);
        selectSprite.updateHitbox();
        selectSprite.x = 48;
        
        add(frameDeco);
        add(titleText);
        add(decoText);
        add(sepDeco);
        add(categoryOptions);
    }
    
    override function update(elapsed:Float)
    {
        super.update(elapsed);
        
        var selectedText:FlxText = categoryOptions.members[currentCategoryItem];
        var targetY:Float = selectedText.y + (selectedText.height - selectSprite.height) * 0.5;
        
        switch (currentSelectionMenu)
        {
            case CATEGORY:
                selectSprite.y += (targetY - selectSprite.y) * 0.06;
                selectCategory();
                for (text in categoryOptions)
                {
                    var targetColor:FlxColor = text == selectedText ? FlxColor.BLACK : FlxColor.WHITE;
                    text.color = FlxColor.interpolate(text.color, targetColor, 0.06);
                }
            case OPTIONS:
                //
        }
        
        if (FlxG.keys.justPressed.ENTER)
            switch (currentSelectionMenu)
            {
                case CATEGORY:
                    currentSelectionMenu = OPTIONS;
                case OPTIONS:
                    //
            }
            
        if (FlxG.keys.justPressed.ESCAPE)
            returnToMenu();
    }
    
    inline function returnToMenu()
    {
        GlobalMixer.sfx.play("assets/sounds/sfx_back.ogg");
        FlxG.camera.fade(FlxColor.BLACK, 0.35, false, () -> FlxG.switchState(() -> new MainMenuState()));
    }
    
    function selectCategory()
    {
        if (FlxG.keys.anyJustPressed([UP, W]))
        {
            if (currentCategoryItem <= 0)
                return;
                
            currentCategoryItem--;
        }
        
        if (FlxG.keys.anyJustPressed([DOWN, S]))
        {
            if (currentCategoryItem < 0 || currentCategoryItem >= categoryOptions.members.length - 1)
                return;
                
            currentCategoryItem++;
        }
    }
}

class SettingsSliderOption extends FlxTypedSpriteGroup<FlxSprite>
{
    var stepsSprites:Array<FlxSprite> = [];
    
    public function new(label:String, min:Int, max:Int, step:Int)
    {
        super();
    }
}
