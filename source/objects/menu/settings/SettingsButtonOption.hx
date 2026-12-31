package objects.menu.settings;

import flixel.util.FlxColor;
import core.Global;
import flixel.text.FlxText;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup.FlxTypedSpriteGroup;

class SettingsButtonOption extends FlxTypedSpriteGroup<FlxSprite> implements ISettingsUI
{
    static inline final SELECTOR_PADDING:Float = 8;
    
    var textLabel:FlxText;
    var contentScale:Float;
    
    public var isSelected:Bool = false;
    public var onAccept:Void->Void;
    
    public function new(label:String, ?onAccept:Void->Void = null, ?contentScale:Float = 0.94)
    {
        super();
        this.onAccept = onAccept;
        this.contentScale = contentScale;
        
        var panelX:Float = FlxG.width * 0.35;
        textLabel = new FlxText();
        textLabel.font = Global.NEXA_BOLD;
        textLabel.size = Std.int(28 * contentScale);
        textLabel.text = label;
        textLabel.updateHitbox();
        textLabel.setPosition(panelX + 32 * contentScale, 2 * contentScale);
        add(textLabel);
    }
    
    public function setLabel(label:String):Void
    {
        textLabel.text = label;
        textLabel.updateHitbox();
    }
    
    public function getSelectorX():Float
        return textLabel.x - SELECTOR_PADDING * contentScale;
        
    public function getSelectorY():Float
        return textLabel.y + (textLabel.height - getSelectorHeight()) * 0.5;
        
    public function getSelectorWidth():Float
    {
        var panelX:Float = FlxG.width * 0.35;
        var contentEndX:Float = panelX + (FlxG.width - panelX - 104) * contentScale + 72 * contentScale;
        return contentEndX - textLabel.x + SELECTOR_PADDING * contentScale * 2;
    }
    
    public function getSelectorHeight():Float
        return textLabel.height + SELECTOR_PADDING * contentScale;
        
    override function update(elapsed:Float)
    {
        super.update(elapsed);
        
        var targetColor:FlxColor = isSelected ? FlxColor.BLACK : FlxColor.WHITE;
        textLabel.color = FlxColor.interpolate(textLabel.color, targetColor, 0.06);
        
        if (isSelected && FlxG.keys.justPressed.ENTER && onAccept != null)
            onAccept();
    }
}
