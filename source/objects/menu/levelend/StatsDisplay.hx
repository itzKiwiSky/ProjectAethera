package objects.menu.levelend;

import flixel.FlxG;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.graphics.frames.FlxAtlasFrames;
import flixel.text.FlxText;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup.FlxTypedSpriteGroup;

class StatsDisplay extends FlxTypedSpriteGroup<FlxSprite>
{
    static inline final HYPERSPACE_BOLD:String = "assets/embed/fonts/hyperspace_bold.otf";
    
    var lildeco:FlxSprite;
    var statItemText:Array<FlxText> = [];
    var statItemCountText:Array<FlxText> = [];
    var currentItem:Int = 0;
    
    public var onEnd:Void->Void = () -> {};
    
    var endFunc:Bool = false;
    
    public function new(decoSeparator:FlxSprite, hits:Int, deaths:Int, dashes:Int)
    {
        super();
        
        lildeco = new FlxSprite(896, 272);
        lildeco.frames = FlxAtlasFrames.fromSparrow("assets/images/menu/levelend/separators.png", "assets/images/menu/levelend/separators.xml");
        lildeco.animation.addByNames("lil_deco", ["lil_deco"], 12, true);
        lildeco.animation.addByNames("separator", ["separator"], 12, true);
        lildeco.animation.play("lil_deco");
        lildeco.scale.set(1, 1.4);
        lildeco.setPosition(FlxG.width * 0.5 - lildeco.width * 0.5 + 264, FlxG.height * 0.5 - lildeco.height * 0.5 + 16);
        lildeco.alpha = 0;
        add(lildeco);
        
        addStatItem("hits", hits, decoSeparator.x + 48, decoSeparator.y + 112, lildeco.y - 8);
        addStatItem("deaths", deaths, decoSeparator.x + 48, decoSeparator.y + 172, lildeco.y + 53);
        addStatItem("dashes", dashes, decoSeparator.x + 50, decoSeparator.y + 232, lildeco.y + 112);
        
        for (labelText in statItemText)
            add(labelText);
            
        for (countText in statItemCountText)
            add(countText);
    }
    
    function addStatItem(label:String, count:Int, labelX:Float, labelY:Float, countY:Float):Void
    {
        var labelText = new FlxText();
        labelText.font = HYPERSPACE_BOLD;
        labelText.size = 38;
        labelText.text = label;
        labelText.fieldWidth = 400;
        labelText.color = 0xFFFFFFFF;
        labelText.updateHitbox();
        labelText.setPosition(labelX, labelY);
        labelText.alpha = 0;
        
        var countText = new FlxText();
        countText.font = HYPERSPACE_BOLD;
        countText.size = 38;
        countText.text = StringTools.lpad(Std.string(count), "0", 2);
        countText.fieldWidth = 400;
        countText.color = 0xFFFFFFFF;
        countText.updateHitbox();
        countText.setPosition(lildeco.x + 35, countY);
        countText.alpha = 0;
        
        statItemText.push(labelText);
        statItemCountText.push(countText);
    }
    
    public function revealNextPair():Void
    {
        if (currentItem >= statItemText.length && !endFunc)
        {
            onEnd();
            endFunc = true;
        }
        
        if (currentItem >= statItemText.length)
            return;
            
        if (currentItem == 0)
            FlxTween.tween(lildeco, {alpha: 1}, 0.3, {ease: FlxEase.quadOut});
            
        FlxTween.tween(statItemText[currentItem], {alpha: 1}, 0.3, {ease: FlxEase.quadOut});
        FlxTween.tween(statItemCountText[currentItem], {alpha: 1}, 0.3, {ease: FlxEase.quadOut});
        currentItem++;
    }
}
