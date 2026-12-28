package objects.menu.levelend;

import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup.FlxTypedSpriteGroup;

class LevelEndTransition extends FlxTypedSpriteGroup<FlxSprite>
{
    static inline final TILE_SIZE:Int = 32;
    
    public var onEnd:Void->Void = () -> {};
    
    var cols:Int = Math.ceil(FlxG.width / TILE_SIZE);
    var rows:Int = Math.ceil(FlxG.height / TILE_SIZE);
    
    var cx:Float = 0;
    var cy:Float = 0;
    
    var remaining:Int = 0;
    
    public function new()
    {
        super();
        
        cx = (cols - 1) / 2;
        cy = (rows - 1) / 2;
        
        remaining = cols * rows;
        
        for (y in 0...rows)
        {
            for (x in 0...cols)
            {
                var tile:FlxSprite = new FlxSprite();
                if (FlxG.bitmap.checkCache("1x1px"))
                    tile.loadGraphic(FlxG.bitmap.get("1x1px"));
                else
                    tile.makeGraphic(1, 1, FlxColor.WHITE, false, "1x1px");
                tile.setGraphicSize(TILE_SIZE, TILE_SIZE);
                tile.updateHitbox();
                tile.setPosition(x * TILE_SIZE, y * TILE_SIZE);
                add(tile);
            }
        }
    }
    
    public function playTransition()
    {
        var remaining:Int = members.length;
        
        for (i in 0...members.length)
        {
            var tile:FlxSprite = members[i];
            var x:Int = i % cols;
            var y:Int = Std.int(i / cols);
            
            var dist:Float = Math.abs(x - cx) + Math.abs(y - cy);
            
            tile.scale.set(TILE_SIZE, TILE_SIZE);
            
            FlxTween.tween(tile.scale, {x: 0, y: 0}, 0.3, {
                startDelay: dist * 0.05,
                onComplete: function(_)
                {
                    remaining--;
                    if (remaining == 0 && onEnd != null)
                        onEnd();
                }
            });
        }
    }
}
