package objects.menu.charselect;

import objects.menu.shared.PerspectiveGrid;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.graphics.frames.FlxAtlasFrames;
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
    
    var trees:Array<PerspectiveGridSprite>;
    var palmFrames:FlxAtlasFrames;
    var treeLayerIndex:Int;
    var distSinceSpawn:Float = 0;
    
    public var speed:Float = 200;
    public var treeSpacing:Float = 160;
    
    var startHorizon:Float = 200;
    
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
        
        var gridBG:FlxSprite = FlxGradient.createGradientFlxSprite(1, gridH, [0xFF550083, 0xFF890098]);
        gridBG.scale.x = FlxG.width;
        gridBG.updateHitbox();
        gridBG.scrollFactor.set(0.8, 0.8);
        add(gridBG);
        
        botGrid = new PerspectiveGrid(0, 0, gridW, gridH);
        botGrid.fadeHeight = 0.04;
        botGrid.horizonFade = 0.8;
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
        sun.loadGraphic("assets/images/menu/charselect/sun_colored.png");
        sun.scale.set(0.72, 0.72);
        sun.updateHitbox();
        sun.screenCenter(X);
        sun.y = 96;
        sun.scrollFactor.set(0.35, 0.35);
        add(sun);
        
        mountains = new FlxBackdrop("assets/images/menu/charselect/mountains.png", X);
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
        
        palmFrames = FlxAtlasFrames.fromSparrow("assets/images/menu/charselect/palm_trees.png", "assets/images/menu/charselect/palm_trees.xml");
        treeLayerIndex = members.length;
        trees = new Array<PerspectiveGridSprite>();
    }
    
    override public function update(elapsed:Float):Void
    {
        var step:Float = speed * elapsed;
        botGrid.scrollY -= step;
        
        distSinceSpawn += step;
        
        while (distSinceSpawn >= treeSpacing)
        {
            distSinceSpawn -= treeSpacing;
            spawnTree();
        }
        
        super.update(elapsed);
        
        var i:Int = trees.length - 1;
        while (i >= 0)
        {
            var t = trees[i];
            if (!t.alive)
            {
                trees.splice(i, 1);
                remove(t, true);
                t.destroy();
            }
            i--;
        }
    }
    
    function createPalm(worldX:Float, useFuturistic:Bool = false):PerspectiveGridSprite
    {
        var palm:PerspectiveGridSprite = new PerspectiveGridSprite(botGrid, worldX, botGrid.frameHeight);
        palm.frames = palmFrames;
        for (i in 1...6)
            palm.animation.addByNames('variation$i', ['palm_variation$i'], 0, true);
            
        palm.animation.play(useFuturistic ? 'variation5' : 'variation${FlxG.random.int(1, 4)}');
        palm.anchorY = 1;
        palm.scrollFactor.set(0.8, 0.8);
        return palm;
    }
    
    function spawnTree():Void
    {
        var palmRight:PerspectiveGridSprite = createPalm(-FlxG.random.float(350, 800));
        insert(treeLayerIndex, palmRight);
        var palmLeft:PerspectiveGridSprite = createPalm(FlxG.random.float(350, 800));
        insert(treeLayerIndex + 1, palmLeft);
        trees.push(palmRight);
        trees.push(palmLeft);
    }
}
