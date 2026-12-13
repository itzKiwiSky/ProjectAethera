package states;

import flixel.FlxObject;
import flixel.addons.display.FlxBackdrop;
import objects.menu.PerspectiveGrid;
import openfl.Assets;
import flixel.math.FlxMath;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.util.FlxGradient;
import core.save.UserPreferences;
import core.Global;
import flixel.FlxSprite;
import flixel.util.FlxColor;
import flixel.FlxG;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;

using StringTools;

class CustomizationState extends FlxState
{
    static inline final SPRITE_SIZE:Int = 48;
    static inline final SPRITE_SIZE_DEAFULT_SIZE:Int = 118;
    static inline final SPRITE_PREVIEW_SIZE:Int = 96;
    static inline final SPRITE_BASE_PATH:String = "assets/images/skins";
    static var SKIN_COUNT:Int = 28;
    static inline final GRID_COLUMNS:Int = 10;
    static inline final GRID_ITEM_SIZE:Int = 64;
    static inline final GRID_SPACING:Int = 12;
    
    var canSelect:Bool = false;
    
    var camObj:FlxObject;
    
    var playerPreview:FlxSprite;
    var gradientDeco:FlxSprite;
    var titleText:FlxText;
    var selectionBorder:FlxSprite;
    var botGrid:PerspectiveGrid;
    var mountains:FlxBackdrop;
    var sun:FlxSprite;
    
    var previews:FlxTypedGroup<FlxSprite>;
    var selectedIndex:Int = 0;
    var returning:Bool = false;
    
    override function create()
    {
        persistentUpdate = true;
        
        FlxG.camera.fade(FlxColor.BLACK, 1, true, () -> canSelect = true);
        Global.playDefaultMenuSong();
        
        camObj = new FlxObject();
        camObj.screenCenter();
        camObj.y = FlxG.height * 2;
        add(camObj);
        
        FlxG.camera.follow(camObj, null, 0.4);
        
        PerspectiveGrid.spacingX = 250;
        PerspectiveGrid.spacingY = 80;
        
        var bgS:FlxSprite = new FlxSprite();
        bgS.makeGraphic(1, 1, 0xFF1B0A1F);
        bgS.setGraphicSize(FlxG.width, FlxG.height);
        bgS.updateHitbox();
        bgS.screenCenter();
        add(bgS);
        
        botGrid = new PerspectiveGrid(0, 0, FlxG.width, 250);
        botGrid.fadeHeight = 0.3;
        botGrid.horizonFade = 0.5;
        botGrid.vanishY = 0;
        botGrid.thickness = 6;
        botGrid.lineColor = 0xFFD821E5;
        botGrid.updateHitbox();
        botGrid.screenCenter();
        botGrid.scrollFactor.set(0.8, 0.8);
        botGrid.y = FlxG.height - botGrid.height;
        botGrid.flipY = true;
        add(botGrid);
        
        titleText = new FlxText(0, 32, FlxG.width, "Player Customization");
        titleText.font = "assets/embed/fonts/nexa_bold.otf";
        titleText.size = 26;
        titleText.alignment = CENTER;
        titleText.antialiasing = true;
        add(titleText);
        
        sun = new FlxSprite();
        sun.loadGraphic("assets/images/menu/sun_colored.png");
        sun.scale.set(0.72, 0.72);
        sun.updateHitbox();
        sun.screenCenter(X);
        sun.y = 96;
        sun.scrollFactor.set(0.35, 0.35);
        add(sun);
        
        mountains = new FlxBackdrop("assets/images/menu/mountains.png", X);
        mountains.scale.set(0.5, 0.5);
        mountains.updateHitbox();
        mountains.screenCenter(X);
        mountains.scrollFactor.set(0.4, 0.4);
        mountains.y = botGrid.y - mountains.height;
        mountains.color = 0xFF7A288D;
        add(mountains);
        
        playerPreview = new FlxSprite();
        playerPreview.loadGraphic(getSkinPath(selectedIndex + 1));
        playerPreview.setGraphicSize(SPRITE_PREVIEW_SIZE, SPRITE_PREVIEW_SIZE);
        playerPreview.updateHitbox();
        playerPreview.screenCenter(X);
        playerPreview.y = 96;
        add(playerPreview);
        
        gradientDeco = FlxGradient.createGradientFlxSprite(512, 2, [
            FlxColor.TRANSPARENT,
            FlxColor.WHITE,
            FlxColor.WHITE,
            FlxColor.WHITE,
            FlxColor.TRANSPARENT
        ], 1, 0);
        gradientDeco.updateHitbox();
        gradientDeco.screenCenter(X);
        gradientDeco.y = playerPreview.y + playerPreview.height + 16;
        add(gradientDeco);
        
        selectionBorder = new FlxSprite().makeGraphic(GRID_ITEM_SIZE, GRID_ITEM_SIZE, FlxColor.WHITE);
        add(selectionBorder);
        
        previews = new FlxTypedGroup<FlxSprite>();
        add(previews);
        
        SKIN_COUNT = getSkinCount();
        
        createSkinGrid();
        updateSelection(true);
        
        var preview:FlxSprite = previews.members[0];
        if (preview != null)
        {
            selectionBorder.x = preview.x - (GRID_ITEM_SIZE - preview.width) * 0.5;
            selectionBorder.y = preview.y - (GRID_ITEM_SIZE - preview.width) * 0.5;
        }
        
        final wid:Int = 256;
        var gradTop:FlxSprite = FlxGradient.createGradientFlxSprite(FlxG.width, wid, [FlxColor.BLACK, FlxColor.TRANSPARENT]);
        var gradBot:FlxSprite = FlxGradient.createGradientFlxSprite(FlxG.width, wid, [FlxColor.TRANSPARENT, FlxColor.BLACK]);
        gradTop.updateHitbox();
        gradTop.alpha = 0.5;
        gradBot.updateHitbox();
        gradBot.y = FlxG.height - wid;
        
        add(gradTop);
        add(gradBot);
        
        FlxTween.tween(camObj, {y: FlxG.height * 0.5}, 1.5, {
            ease: FlxEase.backOut,
            onComplete: (_) -> canSelect = true,
        });
        
        super.create();
    }
    
    override function update(elapsed:Float)
    {
        super.update(elapsed);
        
        botGrid.scrollY -= 200 * elapsed;
        botGrid.scrollX -= 160 * elapsed;
        mountains.x -= 50 * elapsed;
        
        if (!canSelect || returning)
            return;
            
        if (FlxG.keys.anyJustPressed([LEFT, A]))
            moveSelection(-1, 0);
        else if (FlxG.keys.anyJustPressed([RIGHT, D]))
            moveSelection(1, 0);
        else if (FlxG.keys.anyJustPressed([UP, W]))
            moveSelection(0, -1);
        else if (FlxG.keys.anyJustPressed([DOWN, S]))
            moveSelection(0, 1);
            
        if (FlxG.keys.justPressed.ESCAPE)
            returnToMenu();
            
        var preview:FlxSprite = previews.members[selectedIndex];
        if (preview != null)
        {
            selectionBorder.x = FlxMath.lerp(selectionBorder.x, preview.x - (GRID_ITEM_SIZE - preview.width) * 0.5, 0.076);
            selectionBorder.y = FlxMath.lerp(selectionBorder.y, preview.y - (GRID_ITEM_SIZE - preview.width) * 0.5, 0.076);
        }
    }
    
    function createSkinGrid()
    {
        final gridWidth:Float = GRID_COLUMNS * GRID_ITEM_SIZE + (GRID_COLUMNS - 1) * GRID_SPACING;
        var startX:Float = (FlxG.width - gridWidth) / 2;
        var startY:Float = gradientDeco.y + gradientDeco.height + 26;
        
        for (i in 0...SKIN_COUNT)
        {
            var column:Int = i % GRID_COLUMNS;
            var row:Int = Std.int(i / GRID_COLUMNS);
            
            var icon:FlxSprite = new FlxSprite();
            icon.loadGraphic(getSkinPath(i + 1));
            icon.setGraphicSize(SPRITE_SIZE, SPRITE_SIZE);
            icon.updateHitbox();
            icon.x = startX + column * (GRID_ITEM_SIZE + GRID_SPACING) + (GRID_ITEM_SIZE - icon.width) / 2;
            icon.y = startY + row * (GRID_ITEM_SIZE + GRID_SPACING) + (GRID_ITEM_SIZE - icon.height) / 2;
            previews.add(icon);
        }
    }
    
    function moveSelection(deltaX:Int, deltaY:Int)
    {
        var column:Int = selectedIndex % GRID_COLUMNS;
        var row:Int = Std.int(selectedIndex / GRID_COLUMNS);
        column = Std.int(Math.max(0, Math.min(GRID_COLUMNS - 1, column + deltaX)));
        row = Std.int(Math.max(0, Math.min(Std.int((SKIN_COUNT - 1) / GRID_COLUMNS), row + deltaY)));
        
        var nextIndex:Int = row * GRID_COLUMNS + column;
        if (nextIndex >= SKIN_COUNT)
            nextIndex = SKIN_COUNT - 1;
            
        selectSkin(nextIndex);
    }
    
    function selectSkin(index:Int)
    {
        if (index < 0 || index >= SKIN_COUNT)
            return;
            
        selectedIndex = index;
        updateSelection(false);
    }
    
    function updateSelection(centerPreview:Bool)
    {
        UserPreferences.icon = selectedIndex + 1;
        FlxG.save.data.icon = UserPreferences.icon;
        FlxG.save.flush();
        
        playerPreview.loadGraphic(getSkinPath(UserPreferences.icon));
        playerPreview.setGraphicSize(SPRITE_PREVIEW_SIZE, SPRITE_PREVIEW_SIZE);
        playerPreview.updateHitbox();
        playerPreview.screenCenter(X);
        playerPreview.y = 96;
        
        if (!centerPreview)
        {
            FlxTween.cancelTweensOf(playerPreview.scale);
            playerPreview.setGraphicSize(SPRITE_PREVIEW_SIZE + 16, SPRITE_PREVIEW_SIZE + 16);
            playerPreview.updateHitbox();
            playerPreview.screenCenter(X);
            playerPreview.y = 96;
            FlxTween.tween(playerPreview.scale, {x: SPRITE_SIZE / SPRITE_SIZE_DEAFULT_SIZE, y: SPRITE_SIZE / SPRITE_SIZE_DEAFULT_SIZE}, 0.12, {
                ease: FlxEase.backOut,
                onUpdate: (_) ->
                {
                    playerPreview.updateHitbox();
                    playerPreview.screenCenter(X);
                    playerPreview.y = 96;
                }
            });
        }
    }
    
    inline function getSkinPath(index:Int):String
        return '$SPRITE_BASE_PATH/char_$index.png';
        
    function returnToMenu()
    {
        returning = true;
        FlxG.sound.play("assets/sounds/sfx_back.ogg", UserPreferences.sfxVolume);
        FlxG.camera.fade(FlxColor.BLACK, 0.35, false, () -> FlxG.switchState(() -> new MainMenuState()));
    }
    
    inline function getSkinCount():Int
        return Assets.list(IMAGE).filter(p -> p.startsWith(SPRITE_BASE_PATH)).length;
}
