package states;

import flixel.group.FlxSpriteGroup.FlxTypedSpriteGroup;
import flixel.util.FlxColor;
import flixel.text.FlxText;
import core.Sequencer;
import flixel.FlxG;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.FlxSprite;
import flixel.FlxState;

class SplashState extends FlxState
{
    var sequencer:Sequencer;
    
    override function create()
    {
        super.create();
        sequencer = new Sequencer();
        
        var bgSprite:FlxSprite = new FlxSprite();
        bgSprite.makeGraphic(1, 1, FlxColor.WHITE);
        bgSprite.setGraphicSize(FlxG.width, FlxG.height);
        bgSprite.updateHitbox();
        bgSprite.color = FlxColor.BLACK;
        add(bgSprite);
        
        var logo = new FlxSprite();
        logo.loadGraphic("assets/images/boot/logo_final.png");
        logo.scale.set(0.5, 0.5);
        logo.updateHitbox();
        logo.screenCenter(X);
        logo.y = 500;
        logo.alpha = 0;
        add(logo);
        
        var warningText:SplashStateText = new SplashStateText();
        warningText.y = 700;
        warningText.alpha = 0;
        add(warningText);
        
        sequencer.add(0.2, () -> FlxTween.tween(logo, {alpha: 1, y: (FlxG.height - logo.height) * 0.5}, 1, {
            ease: FlxEase.backOut
        }));
        sequencer.add(1.5, () -> FlxTween.tween(logo, {alpha: 0, y: 700}, 1, {
            ease: FlxEase.backIn
        }));
        sequencer.add(1.1, () -> FlxTween.color(bgSprite, 0.4, FlxColor.BLACK, 0xFF090312));
        sequencer.add(0.5, () -> FlxTween.tween(warningText, {alpha: 1, y: 0}, 1, {
            ease: FlxEase.backOut
        }));
        sequencer.add(4, () -> FlxTween.tween(warningText, {alpha: 0, y: 700}, 1, {
            ease: FlxEase.backIn
        }));
        sequencer.add(1.1, () -> FlxTween.color(bgSprite, 0.4, 0xFF090312, FlxColor.BLACK));
        sequencer.add(1.1, () -> FlxG.switchState(() -> new TitleState()));
        
        sequencer.start();
    }
    
    override function update(elapsed:Float)
    {
        super.update(elapsed);
        sequencer.update(elapsed);
    }
}

class SplashStateText extends FlxTypedSpriteGroup<FlxSprite>
{
    public function new()
    {
        super();
        
        var textTitle:FlxText = new FlxText();
        textTitle.font = "assets/embed/fonts/nexa_bold.otf";
        textTitle.size = 40;
        textTitle.text = "PHOTOSENSITIVE WARNING";
        textTitle.updateHitbox();
        textTitle.screenCenter(X);
        textTitle.y = 100;
        add(textTitle);
        
        var textSeparator:FlxSprite = new FlxSprite();
        textSeparator.loadGraphic("assets/images/boot/separator.png");
        textSeparator.updateHitbox();
        textSeparator.screenCenter(X);
        textSeparator.y = 170;
        add(textSeparator);
        
        var textMiddle:FlxText = new FlxText();
        textMiddle.font = "assets/embed/fonts/nexa_light.otf";
        textMiddle.size = 36;
        textMiddle.text = "This game contains flashing lights and patterns\nthat may trigger seizures in individuals\nwith photosensitive epilepsy.\nPlayer discretion is advised.";
        textMiddle.alignment = CENTER;
        textMiddle.updateHitbox();
        textMiddle.screenCenter(X);
        textMiddle.y = 250;
        add(textMiddle);
        
        dirty = true;
    }
}
