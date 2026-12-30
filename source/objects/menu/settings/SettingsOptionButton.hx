package objects.menu.settings;

import flixel.util.FlxColor;
import flixel.FlxG;
import core.Global;
import flixel.text.FlxText;
import flixel.group.FlxSpriteGroup.FlxTypedSpriteGroup;
import flixel.FlxSprite;

class SettingsOptionButton extends FlxTypedSpriteGroup<FlxSprite>
{
    var label:FlxText;
    var selectSprite:FlxSprite;
    
    var isSelected:Bool = false;
    
    public function new(text:String)
    {
        super();
        selectSprite = new FlxSprite();
        if (FlxG.bitmap.checkCache("1x1px"))
            selectSprite.loadGraphic(FlxG.bitmap.get("1x1px"));
        else
            selectSprite.makeGraphic(1, 1, FlxColor.WHITE, false, "1x1px");
        selectSprite.visible = false;
        add(selectSprite);
        
        label = new FlxText();
        label.font = Global.NEXA_LIGHT;
        label.size = 32;
        label.text = text;
        label.updateHitbox();
        add(label);
        
        selectSprite.setGraphicSize(label.width + 16, label.height + 8);
        selectSprite.updateHitbox();
        
        label.x = selectSprite.x + 8;
        label.y = selectSprite.y + (selectSprite.height - label.height) * 0.5;
    }
    
    public function select()
    {
        if (isSelected)
        {
            selectSprite.visible = true;
        }
    }
}
