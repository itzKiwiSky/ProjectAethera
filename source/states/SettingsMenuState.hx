package states;

import flixel.FlxG;
import haxe.ui.containers.VBox;
import flixel.graphics.frames.FlxAtlasFrames;
import flixel.text.FlxText;
import flixel.FlxSprite;
import flixel.util.FlxColor;
import flixel.FlxState;

class SettingsMenuState extends FlxState
{
    var isSelectingCategory:Bool = false;
    
    var frameDeco:FlxSprite;
    var decoText:FlxSprite;
    var titleText:FlxText;
    var sepDeco:FlxSprite;
    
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
        titleText.font = "assets/fonts/nexa_bold.otf";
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
        
        add(frameDeco);
        add(titleText);
        add(decoText);
        add(sepDeco);
    }
}
