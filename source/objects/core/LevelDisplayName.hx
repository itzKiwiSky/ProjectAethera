package objects.core;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.math.FlxMath;
import flixel.math.FlxRect;
import flixel.text.FlxText;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.group.FlxSpriteGroup.FlxTypedSpriteGroup;
import flixel.system.FlxAssets.FlxShader;

class LevelDisplayName extends FlxTypedSpriteGroup<FlxSprite>
{
    var levelNameDisplayBox:FlxSprite;
    var levelNameDisplayIcon:FlxSprite;
    var levelNameTitle:FlxText;
    var levelNameAuthors:FlxText;
    
    var titleFade:FadeShader = new FadeShader();
    var authorsFade:FadeShader = new FadeShader();
    
    var boxClip:FlxRect = new FlxRect();
    var tween:FlxTween;
    var time:Float = 0;
    
    static inline final NEXA_FONT_BOLD_PATH:String = "assets/embed/fonts/nexa_bold.otf";
    static inline final NEXA_FONT_LIGHT_PATH:String = "assets/embed/fonts/nexa_light.otf";
    
    // posicoes relativas ao grupo
    static inline final ICON_X:Float = 4;
    static inline final BOX_X:Float = 64;
    static inline final BOX_Y:Float = 24;
    static inline final TEXT_X:Float = 188;
    static inline final TITLE_Y:Float = 53;
    static inline final AUTHORS_Y:Float = 86;
    
    static inline final TOTAL_TIME:Float = 1.15;
    
    public function new(levelName:String = "", levelAuthors:String = "")
    {
        super();
        
        levelNameDisplayBox = new FlxSprite();
        if (FlxG.bitmap.checkCache("base_level_display"))
            levelNameDisplayBox.loadGraphic(FlxG.bitmap.get("base_level_display"));
        else
            levelNameDisplayBox.loadGraphic("assets/images/game/ui/base_level_display.png", false, 0, 0, false, "base_level_display");
            
        levelNameDisplayBox.scale.set(0.32, 0.32);
        levelNameDisplayBox.updateHitbox();
        add(levelNameDisplayBox);
        
        levelNameDisplayIcon = new FlxSprite();
        if (FlxG.bitmap.checkCache("icon_level_display"))
            levelNameDisplayIcon.loadGraphic(FlxG.bitmap.get("icon_level_display"));
        else
            levelNameDisplayIcon.loadGraphic("assets/images/game/ui/icon_level_display.png", false, 0, 0, false, "icon_level_display");
            
        levelNameDisplayIcon.scale.set(0.32, 0.32); // ignore this fm specific float shit //
        levelNameDisplayIcon.updateHitbox();
        add(levelNameDisplayIcon);
        
        levelNameTitle = new FlxText();
        levelNameTitle.font = NEXA_FONT_BOLD_PATH;
        levelNameTitle.size = 24;
        levelNameTitle.shader = titleFade;
        add(levelNameTitle);
        
        levelNameAuthors = new FlxText();
        levelNameAuthors.font = NEXA_FONT_LIGHT_PATH;
        levelNameAuthors.size = 18;
        levelNameAuthors.shader = authorsFade;
        add(levelNameAuthors);
        
        setData(levelName, levelAuthors);
    }
    
    public function setData(levelName:String, levelAuthors:String)
    {
        levelNameTitle.text = levelName;
        levelNameAuthors.text = levelAuthors;
        apply(time);
    }
    
    public function play(?onFinish:Void->Void)
    {
        animateTo(TOTAL_TIME, onFinish);
    }
    
    public function close(?onFinish:Void->Void)
    {
        animateTo(0, onFinish);
    }

    public function resetAnimation()
    {
        if (tween != null)
        {
            tween.cancel();
            tween = null;
        }

        apply(0);
    }
    
    // anda do instante atual ate o destino, entao da pra inverter no meio
    function animateTo(target:Float, ?onFinish:Void->Void)
    {
        if (tween != null)
            tween.cancel();
            
        if (time == target)
        {
            if (onFinish != null)
                onFinish();
            return;
        }
        
        tween = FlxTween.num(time, target, Math.abs(target - time), {
            onComplete: function(_)
            {
                if (onFinish != null)
                    onFinish();
            }
        }, apply);
    }
    
    // desenha o estado da animacao no instante t (segundos)
    function apply(t:Float)
    {
        time = t;
        
        // icone: desliza da esquerda, sem clip
        var icon = levelNameDisplayIcon;
        icon.visible = t > 0;
        icon.x = x + FlxMath.lerp(-icon.width, ICON_X, progress(t, 0, 0.4));
        icon.y = y + BOX_Y + (levelNameDisplayBox.height - icon.height) / 2;
        
        // base: sai de tras do icone
        var box = levelNameDisplayBox;
        var maskX = ICON_X + icon.width / 2;
        var boxX = FlxMath.lerp(maskX - box.width, BOX_X, progress(t, 0.3, 0.5));
        var cut = Math.max(0, (maskX - boxX) / box.scale.x);
        
        box.setPosition(x + boxX, y + BOX_Y);
        box.visible = cut < box.frameWidth;
        boxClip.set(cut, 0, box.frameWidth - cut, box.frameHeight);
        box.clipRect = boxClip;
        
        // letras: deslizam com fade
        slideText(levelNameTitle, titleFade, TITLE_Y, progress(t, 0.5, 0.45));
        slideText(levelNameAuthors, authorsFade, AUTHORS_Y, progress(t, 0.7, 0.45));
    }
    
    function slideText(text:FlxText, fade:FadeShader, offsetY:Float, p:Float)
    {
        var hidden = 1 - p;
        text.setPosition(x + TEXT_X - text.width * hidden, y + offsetY);
        text.visible = p > 0;
        fade.edge.value = [hidden * 1.15 - 0.15];
    }
    
    function progress(t:Float, delay:Float, duration:Float):Float
    {
        return FlxEase.cubeOut(FlxMath.bound((t - delay) / duration, 0, 1));
    }
    
    override public function destroy()
    {
        if (tween != null)
            tween.cancel();
            
        super.destroy();
    }
}

class FadeShader extends FlxShader
{
    @:glFragmentSource('
        #pragma header
        uniform float edge;
        uniform float size;

        void main()
        {
            vec2 uv = openfl_TextureCoordv;
            gl_FragColor = flixel_texture2D(bitmap, uv) * smoothstep(edge, edge + size, uv.x);
        }
    ')
    public function new()
    {
        super();
        edge.value = [0.0];
        size.value = [0.15];
    }
}
