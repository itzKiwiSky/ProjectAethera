package objects.menu.charselect;

import objects.menu.shared.PerspectiveGrid;
import flixel.FlxG;
import flixel.FlxSprite;

class PerspectiveGridSprite extends FlxSprite
{
    public var grid:PerspectiveGrid;
    public var worldX:Float; // deslocamento lateral a partir do centro
    public var baseScale:Float = 1;
    
    var startY:Float;
    var startScrollX:Float;
    var startScrollY:Float;
    
    public var anchorY:Float = 0.5;
    
    public function new(grid:PerspectiveGrid, worldX:Float, startY:Float)
    {
        super();
        this.grid = grid;
        this.worldX = worldX;
        this.startY = startY;
        startScrollX = grid.scrollX;
        startScrollY = grid.scrollY;
    }
    
    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);
        
        var w:Float = grid.frameWidth;
        var h:Float = grid.frameHeight;
        
        var ly:Float = startY + (grid.scrollY - startScrollY);
        var lx:Float = worldX + (grid.scrollX - startScrollX);
        var persp:Float = 1 - ly / (h - grid.vanishY);
        
        var sx:Float = grid.x + w / 2 + lx * persp;
        var sy:Float = grid.flipY ? grid.y + h - ly : grid.y + ly;
        
        scale.set(baseScale * persp, baseScale * persp);
        setPosition(sx - frameWidth / 2, sy - (anchorY - 0.5) * frameHeight * scale.y - frameHeight / 2);
        
        // mesmo fade do horizonte do grid
        var t:Float = Math.max(0, Math.min(1, (h - ly) / Math.max(grid.horizonFade * h, 0.001)));
        alpha = t * t * (3 - 2 * t);
        
        if ((ly < 0 && !isOnScreen()) || sx < -200 || sx > FlxG.width + 200)
            kill();
    }
}
