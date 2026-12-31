package objects.menu.settings;

import flixel.util.FlxColor;
import core.Global;
import flixel.FlxG;
import flixel.text.FlxText;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup.FlxTypedSpriteGroup;

class SettingsSliderOption extends FlxTypedSpriteGroup<FlxSprite> implements ISettingsUI
{
    var stepsSprites:Array<FlxSprite> = [];
    var targetScales:Array<Float> = [];
    
    var textLabel:FlxText;
    var valueLabel:FlxText;
    var leftArrow:FlxText;
    var rightArrow:FlxText;
    
    public var isSelected:Bool = false;
    
    public var value:Float = 0;
    public var min:Float = 0;
    public var max:Float = 0;
    public var step:Float = 0;
    
    static inline final SEGMENT_COUNT:Int = 18;
    static inline final SEGMENT_GAP:Int = 5;
    static inline final BAR_HEIGHT:Int = 16;
    static inline final SELECTOR_PADDING:Float = 8;
    
    var onChange:Float->Void;
    var contentScale:Float;
    
    public function new(label:String, min:Float, max:Float, step:Float, value:Float, contentSpacing:Float, contentScale:Float, onChange:Float->Void)
    {
        super();
        this.min = min;
        this.max = max;
        this.step = step;
        this.onChange = onChange;
        this.contentScale = contentScale;
        
        var panelX:Float = FlxG.width * 0.35;
        var barX:Float = panelX + contentSpacing * contentScale;
        
        textLabel = new FlxText();
        textLabel.font = Global.NEXA_BOLD;
        textLabel.size = Std.int(28 * contentScale);
        textLabel.text = label;
        textLabel.updateHitbox();
        textLabel.setPosition(panelX + 32 * contentScale, 2 * contentScale);
        
        add(textLabel);
        
        valueLabel = new FlxText(0, 0, 72 * contentScale, "", Std.int(30 * contentScale));
        valueLabel.font = Global.NEXA_LIGHT;
        valueLabel.alignment = RIGHT;
        valueLabel.updateHitbox();
        valueLabel.x = panelX + (FlxG.width - panelX - 104) * contentScale;
        add(valueLabel);
        
        leftArrow = new FlxText(barX - 52 * contentScale, -2 * contentScale, 36 * contentScale, "<", Std.int(38 * contentScale));
        leftArrow.font = Global.NEXA_BOLD;
        leftArrow.alignment = CENTER;
        leftArrow.updateHitbox();
        add(leftArrow);
        
        var valueX:Float = valueLabel.x;
        var desiredBarWidth:Float = FlxG.width * 0.32 * contentScale;
        var rightArrowX:Float = Math.min(barX + desiredBarWidth + 12 * contentScale, valueX - 48 * contentScale);
        var barWidth:Float = Math.max(0, rightArrowX - barX - 12 * contentScale);
        rightArrow = new FlxText(rightArrowX, -2 * contentScale, 36 * contentScale, ">", Std.int(38 * contentScale));
        rightArrow.font = Global.NEXA_BOLD;
        rightArrow.alignment = CENTER;
        rightArrow.updateHitbox();
        add(rightArrow);
        
        var segmentGap:Float = SEGMENT_GAP * contentScale;
        var segmentHeight:Float = BAR_HEIGHT * contentScale;
        var segmentWidth:Int = Std.int(Math.max(1, (barWidth - segmentGap * (SEGMENT_COUNT - 1)) / SEGMENT_COUNT));
        var segmentY:Float = textLabel.y + (textLabel.height - segmentHeight) * 0.5;
        for (i in 0...SEGMENT_COUNT)
        {
            var segment = new FlxSprite(barX + i * (segmentWidth + segmentGap), segmentY);
            segment.loadGraphic(FlxG.bitmap.get("1x1px"));
            segment.setGraphicSize(segmentWidth, segmentHeight);
            segment.updateHitbox();
            segment.scale.y = segmentHeight * 0.35;
            stepsSprites.push(segment);
            targetScales.push(segmentHeight * 0.35);
            add(segment);
        }
        
        this.value = Math.max(min, Math.min(max, value));
        updateValueDisplay();
    }
    
    public function getSelectorX():Float
        return textLabel.x - SELECTOR_PADDING * contentScale;
        
    public function getSelectorY():Float
        return textLabel.y + (textLabel.height - getSelectorHeight()) * 0.5;
        
    public function getSelectorWidth():Float
        return valueLabel.x + valueLabel.width - textLabel.x + SELECTOR_PADDING * contentScale * 2;
        
    public function getSelectorHeight():Float
        return textLabel.height + 8 * contentScale;
        
    function updateValueDisplay()
    {
        var tenths:Int = Std.int(Math.round(value * 10));
        valueLabel.text = '${Std.int(tenths / 10)}.${tenths % 10}';
        
        var activeSegments:Int = Std.int(Math.round((value - min) / (max - min) * stepsSprites.length));
        for (i in 0...stepsSprites.length)
        {
            if (i < activeSegments)
                targetScales[i] = BAR_HEIGHT * contentScale;
            else
                targetScales[i] = BAR_HEIGHT * contentScale * 0.35;
        }
        
        updateSelectionStyle();
    }
    
    function updateSelectionStyle()
    {
        var targetColor:FlxColor = isSelected ? FlxColor.BLACK : FlxColor.WHITE;
        textLabel.color = FlxColor.interpolate(textLabel.color, targetColor, 0.06);
        valueLabel.color = FlxColor.interpolate(valueLabel.color, targetColor, 0.06);
        leftArrow.color = FlxColor.interpolate(leftArrow.color, targetColor, 0.06);
        rightArrow.color = FlxColor.interpolate(rightArrow.color, targetColor, 0.06);
        for (segment in stepsSprites)
            segment.color = FlxColor.interpolate(segment.color, targetColor, 0.06);
    }
    
    function changeValue(direction:Int)
    {
        var nextValue:Float = Math.max(min, Math.min(max, value + direction * step));
        if (nextValue == value)
            return;
            
        value = nextValue;
        updateValueDisplay();
        if (onChange != null)
            onChange(value);
    }
    
    override function update(elapsed:Float)
    {
        super.update(elapsed);
        updateSelectionStyle();
        
        var animationFactor:Float = Math.min(1, elapsed * 12);
        for (i => segment in stepsSprites)
            segment.scale.y += (targetScales[i] - segment.scale.y) * animationFactor;
            
        if (!isSelected)
            return;
            
        if (FlxG.keys.anyJustPressed([LEFT, A]))
            changeValue(-1);
        if (FlxG.keys.anyJustPressed([RIGHT, D]))
            changeValue(1);
    }
}
