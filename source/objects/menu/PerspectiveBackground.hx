package objects.menu;

import flixel.util.FlxGradient;
import flixel.addons.display.FlxBackdrop;
import flixel.FlxG;
import flixel.group.FlxSpriteGroup.FlxTypedSpriteGroup;
import flixel.FlxSprite;
import flixel.util.FlxColor;
import flixel.util.FlxSpriteUtil;

class PerspectiveBackground extends FlxTypedSpriteGroup<FlxSprite>
{
    var botGrid:PerspectiveGrid;
    var mountains:FlxBackdrop;
    var sun:FlxSprite;
    
    public function new()
    {
        super();
        
        var bgS:FlxSprite = new FlxSprite();
        bgS.makeGraphic(1, 1, 0xFF1B0A1F);
        bgS.setGraphicSize(FlxG.width, FlxG.height);
        bgS.updateHitbox();
        bgS.screenCenter();
        add(bgS);
        
        final gridW:Int = FlxG.width;
        final gridH:Int = 250;
        
        PerspectiveGrid.spacingX = 250;
        PerspectiveGrid.spacingY = 80;
        
        var gridBG:FlxSprite = FlxGradient.createGradientFlxSprite(1, gridH, [0xFF8700D1, 0xFFE808FF]);
        gridBG.scale.x = FlxG.width;
        gridBG.updateHitbox();
        add(gridBG);
        
        botGrid = new PerspectiveGrid(0, 0, gridW, gridH);
        botGrid.fadeHeight = 0.3;
        botGrid.horizonFade = 0.5;
        botGrid.vanishY = 0;
        botGrid.thickness = 6;
        botGrid.lineColor = 0xFFFF39EB;
        botGrid.blend = ADD;
        botGrid.updateHitbox();
        botGrid.screenCenter();
        botGrid.scrollFactor.set(0.8, 0.8);
        botGrid.y = FlxG.height - botGrid.height;
        botGrid.flipY = true;
        add(botGrid);
        
        gridBG.screenCenter();
        gridBG.y = FlxG.height - botGrid.height;
        
        sun = new FlxSprite();
        sun.loadGraphic("assets/images/menu/sun_colored.png");
        sun.scale.set(0.72, 0.72);
        sun.updateHitbox();
        sun.screenCenter(X);
        sun.y = 96;
        sun.scrollFactor.set(0.35, 0.35);
        add(sun);
        
        mountains = new FlxBackdrop("assets/images/menu/mountains.png", X);
        mountains.scale.set(0.25, 0.25);
        mountains.updateHitbox();
        mountains.screenCenter(X);
        mountains.scrollFactor.set(0.4, 0.4);
        mountains.y = botGrid.y - mountains.height;
        add(mountains);
        
        var glowMountain:FlxSprite = new FlxSprite();
        glowMountain.loadGraphic("assets/images/effects/fx_rad_grad.png");
        glowMountain.setGraphicSize(FlxG.width * 1.5, 48);
        glowMountain.updateHitbox();
        glowMountain.color = FlxColor.MAGENTA;
        glowMountain.blend = ADD;
        glowMountain.screenCenter(X);
        glowMountain.scrollFactor.set(0.4, 0.4);
        glowMountain.y = mountains.y + mountains.height - glowMountain.height * 0.5;
        glowMountain.alpha = 0.5;
        add(glowMountain);
    }
    
    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);
        // botGrid.scrollX -= 160 * elapsed;
        botGrid.scrollY -= 200 * elapsed;
        // mountains.x -= 50 * elapsed;
    }
}
