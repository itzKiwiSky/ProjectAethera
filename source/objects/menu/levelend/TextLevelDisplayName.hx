package objects.menu.levelend;

import flixel.FlxG;
import flixel.graphics.frames.FlxAtlasFrames;
import flixel.text.FlxText;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup.FlxTypedSpriteGroup;

class TextLevelDisplayName extends FlxTypedSpriteGroup<FlxSprite>
{
    static inline final HYPERSPACE_BOLD:String = "assets/embed/fonts/hyperspace_bold.otf";
    static inline final HYPERSPACE:String = "assets/embed/fonts/hyperspace.otf";
    
    public var decoSeparator(default, null):FlxSprite;
    public var textLevelDisplay(default, null):FlxText;
    public var textLevelArtist(default, null):FlxText;
    
    public function new(levelName:String, levelArtist:String)
    {
        super();
        
        decoSeparator = new FlxSprite(560, 152);
        decoSeparator.frames = FlxAtlasFrames.fromSparrow("assets/images/menu/levelend/separators.png", "assets/images/menu/levelend/separators.xml");
        decoSeparator.animation.addByNames("lil_deco", ["lil_deco"], 12, true);
        decoSeparator.animation.addByNames("separator", ["separator"], 12, true);
        decoSeparator.animation.play("separator");
        decoSeparator.setPosition(FlxG.width * 0.5 - 80, FlxG.height * 0.5 - 208);
        
        textLevelDisplay = new FlxText();
        textLevelDisplay.font = HYPERSPACE_BOLD;
        textLevelDisplay.size = 50;
        textLevelDisplay.text = levelName;
        textLevelDisplay.fieldWidth = 600;
        textLevelDisplay.color = 0xFFFFFFFF;
        textLevelDisplay.updateHitbox();
        textLevelDisplay.setPosition(decoSeparator.x + 24, decoSeparator.y - 47);
        
        textLevelArtist = new FlxText();
        textLevelArtist.font = HYPERSPACE;
        textLevelArtist.size = 30;
        textLevelArtist.text = levelArtist;
        textLevelArtist.fieldWidth = 600;
        textLevelArtist.color = 0xFFFFFFFF;
        textLevelArtist.updateHitbox();
        textLevelArtist.setPosition(decoSeparator.x + 23, decoSeparator.y + 38);
        
        add(decoSeparator);
        add(textLevelDisplay);
        add(textLevelArtist);
    }
}
