package states;

import objects.menu.levelend.TextLevelDisplayName;
import objects.menu.levelend.StatsDisplay;
import objects.menu.levelend.LevelEndTransition;
import flixel.tweens.FlxEase;
import flixel.util.FlxSpriteUtil;
import flixel.tweens.FlxTween;
import flixel.group.FlxSpriteGroup.FlxTypedSpriteGroup;
import flixel.FlxObject;
import flixel.math.FlxMath;
import flixel.sound.FlxSound;
import core.Conductor;
import core.Global.GlobalMixer;
import flixel.util.FlxColor;
import objects.menu.shared.PerspectiveGrid;
import core.MusicSyncedState;
import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.graphics.frames.FlxAtlasFrames;
import flixel.FlxG;

typedef CameraShakeEvent =
{
    var time:Float;
    var duration:Float;
    var intensity:Float;
    var baseAngle:Float;
}

enum abstract AnimationComponents(Int) from Int to Int
{
    var None = 0;
    var Bounce = 1 << 0; // 1
    var Shake = 1 << 1; // 2
    var Zoom = 1 << 2; // 4
    
    // Helper methods
    public inline function has(flag:AnimationComponents):Bool
    {
        return (this & flag) == flag;
    }
    
    public inline function hasAny(flag:AnimationComponents):Bool
    {
        return (this & flag) != 0;
    }
    
    public inline function add(flag:AnimationComponents):AnimationComponents
    {
        return this | flag;
    }
    
    public inline function remove(flag:AnimationComponents):AnimationComponents
    {
        return this & ~flag;
    }
    
    public inline function toggle(flag:AnimationComponents):AnimationComponents
    {
        return this ^ flag;
    }
}

// Project.xml: <window width="1280" height="720" />
class LevelEndState extends MusicSyncedState
{
    var botGrid:PerspectiveGrid;
    var decoFrame:FlxSprite;
    var decoSprite:FlxSprite;
    var resText:FlxText;
    var textLevelDisplayName:TextLevelDisplayName;
    var statsDisplay:StatsDisplay;
    var statsAccuracy:FlxText;
    var pressEnter:FlxSprite;
    var badgeRank:FlxSprite;
    var statsAccuracyCount:FlxText;
    var transitionScreen:LevelEndTransition;
    
    // special camera //
    var cameraObject:FlxObject;
    
    var music:FlxSound;
    
    static inline final HYPERSPACE_BOLD:String = "assets/embed/fonts/hyperspace_bold.otf";
    static inline final HYPERSPACE:String = "assets/embed/fonts/hyperspace.otf";
    static inline final GRID_H:Int = 250;
    static inline final SPEED:Int = 250;
    
    var canPressEnter:Bool = false;
    
    final GRID_W:Int = FlxG.width;
    
    var hits:Int = 0;
    var deaths:Int = 0;
    var dashes:Int = 0;
    var rankScore:Float = 100;
    var levelName:String = "";
    var levelArtist:String = "";
    
    var beatCount:Int = 0;
    
    var objCenterY:Float = 0;
    
    var time:Float = 0;
    
    var cameraShake:CameraShakeEvent = {
        time: 0,
        duration: 0,
        intensity: 0,
        baseAngle: 0,
    };
    
    var animationEffects:AnimationComponents = None;
    
    public function new(levelName:String, levelArtist:String, hits:Int, deaths:Int, dashes:Int)
    {
        super();
        this.levelName = levelName;
        this.levelArtist = levelArtist;
        this.hits = hits;
        this.deaths = deaths;
        this.dashes = dashes;
    }
    
    override public function create():Void
    {
        super.create();
        
        cameraObject = new FlxObject();
        cameraObject.screenCenter();
        objCenterY = cameraObject.screenCenter().y;
        
        rankScore = Math.max(0, Math.min(100, 100 - 2 * hits - 12 * deaths));
        
        PerspectiveGrid.spacingX = 250;
        PerspectiveGrid.spacingY = 80;
        
        botGrid = new PerspectiveGrid(0, 0, GRID_W, GRID_H);
        botGrid.fadeHeight = 0.04;
        botGrid.horizonFade = 0.8;
        botGrid.vanishY = 0;
        botGrid.thickness = 2;
        botGrid.lineColor = FlxColor.WHITE;
        botGrid.blend = ADD;
        botGrid.updateHitbox();
        botGrid.screenCenter();
        botGrid.scrollFactor.set(0.8, 0.8);
        botGrid.y = FlxG.height - botGrid.height;
        botGrid.flipY = true;
        
        var bgS:FlxSprite = new FlxSprite();
        bgS.makeGraphic(1, 1, FlxColor.BLACK);
        bgS.setGraphicSize(FlxG.width, FlxG.height);
        bgS.alpha = 0.45;
        bgS.updateHitbox();
        bgS.screenCenter();
        
        decoFrame = new FlxSprite(-27, -16);
        decoFrame.loadGraphic("assets/images/menu/levelend/deco_frame.png");
        decoFrame.setPosition(-27, -16);
        
        decoSprite = new FlxSprite(61, 22);
        decoSprite.makeGraphic(1, 1, 0xFFFFFFFF);
        decoSprite.scale.set(20, 20);
        decoSprite.updateHitbox();
        decoSprite.angle = 45;
        decoSprite.setPosition(61, 22);
        
        resText = new FlxText();
        resText.font = HYPERSPACE_BOLD;
        resText.size = 32;
        resText.text = "level cleared";
        resText.fieldWidth = 600;
        resText.color = 0xFFFFFFFF;
        resText.updateHitbox();
        resText.setPosition(decoSprite.x + 37, decoSprite.y - 12);
        
        textLevelDisplayName = new TextLevelDisplayName(levelName, levelArtist);
        textLevelDisplayName.alpha = 0;
        statsDisplay = new StatsDisplay(textLevelDisplayName.decoSeparator, hits, deaths, dashes);
        statsDisplay.onEnd = () ->
        {
            badgeRank.visible = true;
            FlxG.camera.fade(FlxColor.WHITE, 0.2, false, () -> FlxG.camera.fade(FlxColor.WHITE, 0.13, true, () ->
            {
                FlxTween.tween(pressEnter, {alpha: 1}, 0.67, {
                    onComplete: (_) -> canPressEnter = true
                });
            }));
        }
        
        pressEnter = new FlxSprite(163, 528);
        pressEnter.loadGraphic("assets/images/menu/levelend/press_enter.png");
        pressEnter.scale.set(0.93, 0.93);
        pressEnter.setPosition(FlxG.width * 0.5 - pressEnter.width * 0.5, FlxG.height - pressEnter.height - 68);
        pressEnter.alpha = 0;
        
        badgeRank = new FlxSprite(64, 152);
        badgeRank.frames = FlxAtlasFrames.fromSparrow("assets/images/menu/shared/rank_badges.png", "assets/images/menu/shared/rank_badges.xml");
        badgeRank.animation.addByNames("a_tier", ["a_tier"], 0, false);
        badgeRank.animation.addByNames("b_tier", ["b_tier"], 0, false);
        badgeRank.animation.addByNames("c_tier", ["c_tier"], 0, false);
        badgeRank.animation.addByNames("f_tier", ["f_tier"], 0, false);
        badgeRank.animation.addByNames("s_tier", ["s_tier"], 0, false);
        badgeRank.animation.play(getRankTier());
        badgeRank.scale.set(1.2, 1.2);
        badgeRank.visible = false;
        
        transitionScreen = new LevelEndTransition();
        
        add(botGrid);
        add(bgS);
        add(decoFrame);
        add(resText);
        add(decoSprite);
        add(textLevelDisplayName);
        add(statsDisplay);
        add(pressEnter);
        add(badgeRank);
        
        add(transitionScreen);
        
        transitionScreen.playTransition();
        
        music = GlobalMixer.music.load("assets/embed/music/80s_tilt.ogg");
        
        Conductor.changeBPM(128);
        
        transitionScreen.onEnd = () ->
        {
            if (music != null)
                if (!music.playing)
                {
                    music.play();
                    music.looped = true;
                }
        };
        
        FlxG.camera.follow(cameraObject, LOCKON, 1);
        
        // FlxG.debugger.visible = true;
    }
    
    function getRankTier():String
    {
        if (rankScore >= 100)
            return "s_tier";
        if (rankScore >= 90)
            return "a_tier";
        if (rankScore >= 75)
            return "b_tier";
        if (rankScore >= 50)
            return "c_tier";
        return "f_tier";
    }
    
    override function update(elapsed:Float)
    {
        time += elapsed;
        if (music != null)
            Conductor.songPosition = music.time;
            
        super.update(elapsed);
        botGrid.scrollY -= SPEED * elapsed;
        botGrid.scrollX += SPEED * elapsed;
        
        cameraObject.y = FlxMath.lerp(cameraObject.y, cameraObject.screenCenter().y, 0.067);
        FlxG.camera.zoom = FlxMath.lerp(FlxG.camera.zoom, 1, 0.067);
        badgeRank.y = FlxMath.lerp(badgeRank.y, 152, 0.067);
        
        updateSpritesShake([badgeRank], elapsed);
        
        if (FlxG.keys.justPressed.SPACE)
            FlxG.log.notice('Beat registered at: $beatCount');
            
        FlxG.watch.add(this, "beatCount", "Beats");
        
        if (canPressEnter)
            if (FlxG.keys.justPressed.ENTER)
                FlxTween.num(1, 0, 0.5, null, (n:Float) ->
                {
                    if (music != null)
                        music.pitch = n;
                        
                    if (music != null)
                        if (music.pitch <= 0)
                            music.stop();
                            
                    FlxG.camera.fade(FlxColor.BLACK, 0.5, false, () -> returnToMenu(true));
                });
    }
    
    inline function returnToMenu(openLevelSelect:Bool):Void
        FlxG.camera.fade(FlxColor.BLACK, 0.4, false, () -> FlxG.switchState(() -> new MainMenuState(openLevelSelect)));
        
    static inline final BEAT_START:Int = 16;
    static inline final BEAT_GROOVE:Int = 32;
    static inline final BEAT_BUILD_UP:Int = 46;
    static inline final BEAT_DROP:Int = 48;
    
    override function onBeatHit()
    {
        beatCount++;
        
        if (beatCount > 7 && beatCount % 5 == 0)
            statsDisplay.revealNextPair();
            
        switch (beatCount)
        {
            case 2:
                var lastX:Float = textLevelDisplayName.x;
                textLevelDisplayName.x -= 176;
                FlxTween.tween(textLevelDisplayName, {x: lastX, alpha: 1}, 0.78, {
                    ease: FlxEase.elasticOut,
                });
            case BEAT_START:
                animationEffects = Bounce;
            case BEAT_GROOVE:
                animationEffects = Bounce | Zoom;
            case BEAT_BUILD_UP:
                animationEffects = None;
            case BEAT_DROP:
                animationEffects = Bounce | Shake | Zoom;
                flash(badgeRank, 0.4);
        }
        
        if (animationEffects.has(Bounce))
            cameraObject.y -= 5;
            
        if (animationEffects.has(Zoom))
            FlxG.camera.zoom = 1.0234;
            
        if (animationEffects.has(Shake))
            shakeAngle(0.2, FlxG.random.float(4, 6));
    }
    
    function flash(sprite:FlxSprite, duration:Float)
    {
        final tint:FlxColor = FlxColor.WHITE;
        var color:FlxColor = tint.rgb;
        final strength:Float = tint.alphaFloat;
        
        FlxTween.num(0, 1, duration, null, (n:Float) ->
        {
            color.alphaFloat = strength * (1 - FlxEase.circIn(n));
            FlxSpriteUtil.setTint(sprite, color);
        });
    }
    
    inline function shakeAngle(duration:Float, intensity:Float)
    {
        cameraShake.duration = duration;
        cameraShake.time = duration;
        cameraShake.intensity = intensity;
    }
    
    inline function updateSpritesShake(spr:Array<FlxSprite>, elapsed:Float)
    {
        if (spr.length == 0)
            return;
            
        for (sprite in spr)
        {
            if (cameraShake.time > 0)
            {
                cameraShake.time -= elapsed;
                var decay:Float = Math.max(cameraShake.time / cameraShake.duration, 0); // 1 -> 0
                sprite.angle = cameraShake.baseAngle + FlxG.random.float(-1, 1) * cameraShake.intensity * decay;
            }
            else
                sprite.angle = cameraShake.baseAngle;
        }
    }
}
