package states;

import flixel.group.FlxSpriteGroup.FlxTypedSpriteGroup;
import flixel.group.FlxGroup.FlxTypedGroup;
import core.Global;
import core.Global.GlobalMixer;
import core.save.UserPreferences;
import flixel.FlxG;
import flixel.graphics.frames.FlxAtlasFrames;
import flixel.text.FlxText;
import flixel.FlxSprite;
import flixel.util.FlxColor;
import flixel.FlxState;

enum SelectionMenu
{
    CATEGORY;
    OPTIONS;
}

typedef AudioSliderSettings =
{
    label:String,
    value:Float,
    onChange:Float->Void
}

typedef OptionItemClick =
{
    label:String,
    getValue:Void->String,
    onChange:Void->Void
}

class SettingsMenuState extends FlxState
{
    var frameDeco:FlxSprite;
    var decoText:FlxSprite;
    var titleText:FlxText;
    var sepDeco:FlxSprite;
    var selectSprite:FlxSprite;
    var optionSelectSprite:FlxSprite;
    
    var categoryOptionsName:Array<String> = ["Video", "Audio", "Gameplay"];
    var categoryOptions:FlxTypedGroup<FlxText>;
    
    public var sliderContentSpacing:Float = 250;
    public var sliderContentScale:Float = 0.94;
    
    var settingsByCategory:Array<Array<ISettingsUI>> = [];
    var optionDisplaysByCategory:Array<Array<FlxTypedSpriteGroup<FlxSprite>>> = [];
    
    var currentSelectionMenu:SelectionMenu = CATEGORY;
    var currentCategoryItem:Int = 0;
    var currentOptionItem:Int = 0;
    
    override public function create():Void
    {
        super.create();
        bgColor = 0xFF000000;
        
        frameDeco = new FlxSprite(-26, -14);
        frameDeco.loadGraphic("assets/images/menu/shared/deco_frame.png");
        frameDeco.setPosition(-26, -14);
        
        decoText = new FlxSprite(54, 16);
        if (FlxG.bitmap.checkCache("1x1px"))
            decoText.loadGraphic(FlxG.bitmap.get("1x1px"));
        else
            decoText.makeGraphic(1, 1, FlxColor.WHITE, false, "1x1px");
        decoText.scale.set(32, 32);
        decoText.updateHitbox();
        decoText.angle = 45;
        decoText.setPosition(54, 16);
        
        titleText = new FlxText();
        titleText.font = Global.NEXA_BOLD;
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
        
        selectSprite = new FlxSprite();
        if (FlxG.bitmap.checkCache("1x1px"))
            selectSprite.loadGraphic(FlxG.bitmap.get("1x1px"));
        else
            selectSprite.makeGraphic(1, 1, FlxColor.WHITE, false, "1x1px");
            
        add(selectSprite);
        
        categoryOptions = new FlxTypedGroup<FlxText>();
        for (i in 0...categoryOptionsName.length)
        {
            settingsByCategory.push([]);
            optionDisplaysByCategory.push([]);
        }
        
        final startY:Float = 128;
        final fontSize:Int = 40;
        
        var lastLength:Float = 0;
        
        for (i in 0...categoryOptionsName.length)
        {
            var item:String = categoryOptionsName[i];
            var text:FlxText = new FlxText();
            text.font = Global.NEXA_BOLD;
            text.size = fontSize;
            text.text = item;
            text.updateHitbox();
            text.x = 64;
            text.y = startY + (text.height + fontSize + 4) * i;
            
            if (text.width > lastLength)
                lastLength = text.width;
                
            categoryOptions.add(text);
        }
        
        selectSprite.setGraphicSize(lastLength + 32, categoryOptions.members[0].height + 8);
        selectSprite.updateHitbox();
        selectSprite.x = 48;
        
        add(frameDeco);
        add(titleText);
        add(decoText);
        add(sepDeco);
        add(categoryOptions);
        
        var audioSettings:Array<AudioSliderSettings> = [
            {
                label: "MASTER",
                value: UserPreferences.masterVolume * 10,
                onChange: (value:Float) ->
                {
                    UserPreferences.masterVolume = value / 10;
                    GlobalMixer.master.volume = UserPreferences.masterVolume;
                    saveSettings();
                }
            },
            {
                label: "MUSIC",
                value: UserPreferences.musicVolume * 10,
                onChange: (value:Float) ->
                {
                    UserPreferences.musicVolume = value / 10;
                    GlobalMixer.music.volume = UserPreferences.musicVolume;
                    saveSettings();
                }
            },
            {
                label: "SFX",
                value: UserPreferences.sfxVolume * 10,
                onChange: (value:Float) ->
                {
                    UserPreferences.sfxVolume = value / 10;
                    GlobalMixer.sfx.volume = UserPreferences.sfxVolume;
                    saveSettings();
                }
            }
        ];
        
        var videoSettings:Array<OptionItemClick> = [
            {
                label: "Shaders",
                getValue: () -> UserPreferences.shaders ? "ON" : "OFF",
                onChange: () ->
                {
                    UserPreferences.shaders = !UserPreferences.shaders;
                    saveSettings();
                }
            }
        ];
        
        #if desktop
        videoSettings.insert(0, {
            label: "Fullscreen",
            getValue: () -> UserPreferences.fullscreen ? "ON" : "OFF",
            onChange: () ->
            {
                UserPreferences.fullscreen = !UserPreferences.fullscreen;
                FlxG.fullscreen = UserPreferences.fullscreen;
                saveSettings();
            }
        });
        #end
        
        var gameplaySettings:Array<OptionItemClick> = [
            {
                label: "Dash mode",
                getValue: () -> UserPreferences.dashMode ? "DOUBLE TAP" : "SHIFT",
                onChange: () ->
                {
                    UserPreferences.dashMode = !UserPreferences.dashMode;
                    saveSettings();
                }
            }
        ];
        
        for (i => setting in audioSettings)
        {
            var option:SettingsSliderOption = new SettingsSliderOption(setting.label, 0, 10, 0.5, setting.value, sliderContentSpacing, sliderContentScale, setting.onChange);
            option.y = 160 + i * 88 * sliderContentScale;
            option.visible = false;
            registerOption("Audio", option, option);
        }
        
        for (i => setting in videoSettings)
        {
            var option:SettingsButtonOption = createOptionButton(setting, 160 + i * 88 * sliderContentScale);
            registerOption("Video", option, option);
        }
        
        for (i => setting in gameplaySettings)
        {
            var option:SettingsButtonOption = createOptionButton(setting, 160 + i * 88 * sliderContentScale);
            registerOption("Gameplay", option, option);
        }
        
        optionSelectSprite = new FlxSprite();
        optionSelectSprite.loadGraphic(FlxG.bitmap.get("1x1px"));
        var selectorWidth:Float = 0;
        var selectorHeight:Float = 0;
        for (options in settingsByCategory)
        {
            for (option in options)
            {
                selectorWidth = Math.max(selectorWidth, option.getSelectorWidth());
                selectorHeight = Math.max(selectorHeight, option.getSelectorHeight());
            }
        }
        var firstOption:ISettingsUI = settingsByCategory[0][0];
        optionSelectSprite.setGraphicSize(selectorWidth, selectorHeight);
        optionSelectSprite.updateHitbox();
        optionSelectSprite.setPosition(firstOption.getSelectorX(), firstOption.getSelectorY());
        optionSelectSprite.visible = false;
        add(optionSelectSprite);
        
        for (displays in optionDisplaysByCategory)
            for (display in displays)
                add(display);
    }
    
    override function update(elapsed:Float)
    {
        var showingOptions:Bool = currentSelectionMenu == OPTIONS;
        var currentSettings:Array<ISettingsUI> = settingsByCategory[currentCategoryItem];
        var hasVisibleOptions:Bool = showingOptions && currentSettings.length > 0;
        
        categoryOptions.visible = true;
        selectSprite.visible = true;
        optionSelectSprite.visible = hasVisibleOptions;
        for (categoryIndex in 0...settingsByCategory.length)
        {
            var showCategory:Bool = showingOptions && categoryIndex == currentCategoryItem;
            var categorySettings:Array<ISettingsUI> = settingsByCategory[categoryIndex];
            var categoryDisplays:Array<FlxTypedSpriteGroup<FlxSprite>> = optionDisplaysByCategory[categoryIndex];
            for (optionIndex in 0...categorySettings.length)
            {
                categoryDisplays[optionIndex].visible = showCategory;
                categorySettings[optionIndex].isSelected = showCategory && optionIndex == currentOptionItem;
            }
        }
        
        var targetSelectorX:Float = optionSelectSprite.x;
        var targetSelectorY:Float = optionSelectSprite.y;
        var targetSelectorWidth:Float = optionSelectSprite.width;
        var targetSelectorHeight:Float = optionSelectSprite.height;
        if (hasVisibleOptions)
        {
            var selectedOption:ISettingsUI = currentSettings[currentOptionItem];
            targetSelectorX = selectedOption.getSelectorX();
            targetSelectorY = selectedOption.getSelectorY();
            targetSelectorWidth = selectedOption.getSelectorWidth();
            targetSelectorHeight = selectedOption.getSelectorHeight();
            optionSelectSprite.x += (targetSelectorX - optionSelectSprite.x) * 0.06;
            optionSelectSprite.y += (targetSelectorY - optionSelectSprite.y) * 0.06;
            optionSelectSprite.scale.x += (targetSelectorWidth - optionSelectSprite.scale.x) * 0.06;
            optionSelectSprite.scale.y += (targetSelectorHeight - optionSelectSprite.scale.y) * 0.06;
            optionSelectSprite.updateHitbox();
        }
        
        super.update(elapsed);
        
        var selectedText:FlxText = categoryOptions.members[currentCategoryItem];
        var targetY:Float = selectedText.y + (selectedText.height - selectSprite.height) * 0.5;
        
        for (text in categoryOptions)
        {
            var targetColor:FlxColor = text == selectedText ? FlxColor.BLACK : FlxColor.WHITE;
            text.color = FlxColor.interpolate(text.color, targetColor, 0.06);
        }
        selectSprite.y += (targetY - selectSprite.y) * 0.06;
        
        switch (currentSelectionMenu)
        {
            case CATEGORY:
                selectCategory();
                
            case OPTIONS:
                selectOption();
        }
        
        if (FlxG.keys.justPressed.ENTER)
            switch (currentSelectionMenu)
            {
                case CATEGORY:
                    currentOptionItem = 0;
                    currentSelectionMenu = OPTIONS;
                case OPTIONS:
                    //
            }
            
        if (FlxG.keys.justPressed.ESCAPE)
            switch (currentSelectionMenu)
            {
                case CATEGORY:
                    returnToMenu();
                case OPTIONS:
                    currentSelectionMenu = CATEGORY;
            }
    }
    
    function saveSettings()
    {
        FlxG.save.data.masterVolume = UserPreferences.masterVolume;
        FlxG.save.data.musicVolume = UserPreferences.musicVolume;
        FlxG.save.data.sfxVolume = UserPreferences.sfxVolume;
        FlxG.save.data.fullscreen = UserPreferences.fullscreen;
        FlxG.save.data.shaders = UserPreferences.shaders;
        FlxG.save.data.dashMode = UserPreferences.dashMode;
        if (!FlxG.save.flush())
            throw new haxe.Exception("Failed to save settings");
    }
    
    inline function returnToMenu()
    {
        GlobalMixer.sfx.play("assets/sounds/sfx_back.ogg");
        FlxG.camera.fade(FlxColor.BLACK, 0.35, false, () -> FlxG.switchState(() -> new MainMenuState()));
    }
    
    function selectCategory()
    {
        if (FlxG.keys.anyJustPressed([UP, W]))
        {
            if (currentCategoryItem <= 0)
                return;
                
            currentCategoryItem--;
        }
        
        if (FlxG.keys.anyJustPressed([DOWN, S]))
        {
            if (currentCategoryItem < 0 || currentCategoryItem >= categoryOptions.members.length - 1)
                return;
                
            currentCategoryItem++;
        }
    }
    
    function selectOption()
    {
        var optionCount:Int = settingsByCategory[currentCategoryItem].length;
        if (optionCount == 0)
            return;
            
        if (FlxG.keys.anyJustPressed([UP, W]))
            currentOptionItem = Std.int(Math.max(0, currentOptionItem - 1));
            
        if (FlxG.keys.anyJustPressed([DOWN, S]))
            currentOptionItem = Std.int(Math.min(optionCount - 1, currentOptionItem + 1));
    }
    
    function registerOption(categoryName:String, display:FlxTypedSpriteGroup<FlxSprite>, option:ISettingsUI)
    {
        var categoryIndex:Int = categoryOptionsName.indexOf(categoryName);
        if (categoryIndex < 0)
            throw new haxe.Exception('Cannot register setting for unknown category "$categoryName"');
            
        settingsByCategory[categoryIndex].push(option);
        optionDisplaysByCategory[categoryIndex].push(display);
    }

    function createOptionButton(setting:OptionItemClick, y:Float):SettingsButtonOption
    {
        var option:SettingsButtonOption = new SettingsButtonOption('${setting.label}: ${setting.getValue()}', null, sliderContentScale);
        option.onAccept = () ->
        {
            setting.onChange();
            option.setLabel('${setting.label}: ${setting.getValue()}');
        };
        option.y = y;
        option.visible = false;
        return option;
    }
}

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

interface ISettingsUI
{
    public var isSelected:Bool;
    public function getSelectorX():Float;
    public function getSelectorY():Float;
    public function getSelectorWidth():Float;
    public function getSelectorHeight():Float;
}
