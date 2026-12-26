package states;

import flixel.FlxObject;
import flixel.math.FlxMath;
import flixel.sound.FlxSound;
import core.Conductor;
import core.Global.GlobalMixer;
import flixel.util.FlxColor;
import objects.menu.PerspectiveGrid;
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

// Project.xml: <window width="1280" height="720" />
class LevelEndState extends MusicSyncedState
{
    var botGrid:PerspectiveGrid;
    var decoFrame:FlxSprite;
    var decoSprite:FlxSprite;
    var resText:FlxText;
    var lildeco:FlxSprite;
    var decoSeparator:FlxSprite;
    var textLevelDisplay:FlxText;
    var textLevelArtist:FlxText;
    var statsHitsText:FlxText;
    var statsDeaths:FlxText;
    var statsDashes:FlxText;
    var statsAccuracy:FlxText;
    var pressEnter:FlxSprite;
    var statsHitCount:FlxText;
    var badgeRank:FlxSprite;
    var statsDeathCount:FlxText;
    var statsDashesCount:FlxText;
    var statsAccuracyCount:FlxText;
    
    // special camera //
    var cameraObject:FlxObject;
    
    var music:FlxSound;
    
    static inline final HYPERSPACE_BOLD:String = "assets/embed/fonts/hyperspace_bold.otf";
    static inline final HYPERSPACE:String = "assets/embed/fonts/hyperspace.otf";
    static inline final GRID_H:Int = 250;
    static inline final SPEED:Int = 250;
    
    final GRID_W:Int = FlxG.width;
    
    var hits:Int = 0;
    var deaths:Int = 0;
    var dashes:Int = 0;
    var accuracy:Float = 0;
    
    var beatCount:Int = 0;
    
    var objCenterY:Float = 0;
    
    var cameraShake:CameraShakeEvent = {
        time: 0,
        duration: 0,
        intensity: 0,
        baseAngle: 0,
    };
    
    public function new(hits:Int, deaths:Int, dashes:Int)
    {
        super();
        this.hits = hits;
        this.deaths = deaths;
        this.dashes = dashes;
        this.accuracy = 100;
    }
    
    override public function create():Void
    {
        super.create();
        
        cameraObject = new FlxObject();
        cameraObject.screenCenter();
        objCenterY = cameraObject.screenCenter().y;
        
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
        
        lildeco = new FlxSprite(896, 272);
        lildeco.frames = FlxAtlasFrames.fromSparrow("assets/images/menu/levelend/separators.png", "assets/images/menu/levelend/separators.xml");
        lildeco.animation.addByNames("lil_deco", ["lil_deco"], 12, true);
        lildeco.animation.addByNames("separator", ["separator"], 12, true);
        lildeco.animation.play("lil_deco");
        lildeco.scale.set(1, 1.4);
        lildeco.setPosition(FlxG.width * 0.5 - lildeco.width * 0.5 + 264, FlxG.height * 0.5 - lildeco.height * 0.5 + 16);
        
        decoSeparator = new FlxSprite(560, 152);
        decoSeparator.frames = FlxAtlasFrames.fromSparrow("assets/images/menu/levelend/separators.png", "assets/images/menu/levelend/separators.xml");
        decoSeparator.animation.addByNames("lil_deco", ["lil_deco"], 12, true);
        decoSeparator.animation.addByNames("separator", ["separator"], 12, true);
        decoSeparator.animation.play("separator");
        decoSeparator.setPosition(FlxG.width * 0.5 - 80, FlxG.height * 0.5 - 208);
        
        textLevelDisplay = new FlxText();
        textLevelDisplay.font = HYPERSPACE_BOLD;
        textLevelDisplay.size = 50;
        textLevelDisplay.text = "\u0024{level_name}";
        textLevelDisplay.fieldWidth = 600;
        textLevelDisplay.color = 0xFFFFFFFF;
        textLevelDisplay.updateHitbox();
        textLevelDisplay.setPosition(decoSeparator.x + 24, decoSeparator.y - 47);
        
        textLevelArtist = new FlxText();
        textLevelArtist.font = HYPERSPACE;
        textLevelArtist.size = 30;
        textLevelArtist.text = "\u0024{level_artist}";
        textLevelArtist.fieldWidth = 600;
        textLevelArtist.color = 0xFFFFFFFF;
        textLevelArtist.updateHitbox();
        textLevelArtist.setPosition(decoSeparator.x + 23, decoSeparator.y + 38);
        
        statsHitsText = new FlxText();
        statsHitsText.font = HYPERSPACE_BOLD;
        statsHitsText.size = 38;
        statsHitsText.text = "hits";
        statsHitsText.fieldWidth = 400;
        statsHitsText.color = 0xFFFFFFFF;
        statsHitsText.updateHitbox();
        statsHitsText.setPosition(decoSeparator.x + 48, decoSeparator.y + 112);
        
        statsDeaths = new FlxText();
        statsDeaths.font = HYPERSPACE_BOLD;
        statsDeaths.size = 38;
        statsDeaths.text = "deaths";
        statsDeaths.fieldWidth = 400;
        statsDeaths.color = 0xFFFFFFFF;
        statsDeaths.updateHitbox();
        statsDeaths.setPosition(statsHitsText.x, statsHitsText.y + 60);
        
        statsDashes = new FlxText();
        statsDashes.font = HYPERSPACE_BOLD;
        statsDashes.size = 38;
        statsDashes.text = "dashes";
        statsDashes.fieldWidth = 400;
        statsDashes.color = 0xFFFFFFFF;
        statsDashes.updateHitbox();
        statsDashes.setPosition(statsDeaths.x + 2, statsDeaths.y + 60);
        
        statsAccuracy = new FlxText();
        statsAccuracy.font = HYPERSPACE_BOLD;
        statsAccuracy.size = 38;
        statsAccuracy.text = "accuracy";
        statsAccuracy.fieldWidth = 400;
        statsAccuracy.color = 0xFFFFFFFF;
        statsAccuracy.updateHitbox();
        statsAccuracy.setPosition(statsDashes.x, statsDashes.y + 60);
        
        pressEnter = new FlxSprite(163, 528);
        pressEnter.loadGraphic("assets/images/menu/levelend/press_enter.png");
        pressEnter.scale.set(0.93, 0.93);
        pressEnter.setPosition(FlxG.width * 0.5 - pressEnter.width * 0.5, FlxG.height - pressEnter.height - 68);
        
        statsHitCount = new FlxText();
        statsHitCount.font = HYPERSPACE_BOLD;
        statsHitCount.size = 38;
        statsHitCount.text = "00";
        statsHitCount.fieldWidth = 400;
        statsHitCount.color = 0xFFFFFFFF;
        statsHitCount.updateHitbox();
        statsHitCount.setPosition(lildeco.x + 35, lildeco.y - 8);
        
        badgeRank = new FlxSprite(64, 152);
        badgeRank.frames = FlxAtlasFrames.fromSparrow("assets/images/menu/shared/rank_badges.png", "assets/images/menu/shared/rank_badges.xml");
        badgeRank.animation.addByNames("a_tier", ["a_tier"], 0, false);
        badgeRank.animation.addByNames("b_tier", ["b_tier"], 0, false);
        badgeRank.animation.addByNames("c_tier", ["c_tier"], 0, false);
        badgeRank.animation.addByNames("f_tier", ["f_tier"], 0, false);
        badgeRank.animation.addByNames("s_tier", ["s_tier"], 0, false);
        badgeRank.animation.play("a_tier");
        badgeRank.scale.set(1.2, 1.2);
        
        statsDeathCount = new FlxText();
        statsDeathCount.font = HYPERSPACE_BOLD;
        statsDeathCount.size = 38;
        statsDeathCount.text = "00";
        statsDeathCount.fieldWidth = 400;
        statsDeathCount.color = 0xFFFFFFFF;
        statsDeathCount.updateHitbox();
        statsDeathCount.setPosition(lildeco.x + 35, lildeco.y + 53);
        
        statsDashesCount = new FlxText();
        statsDashesCount.font = HYPERSPACE_BOLD;
        statsDashesCount.size = 38;
        statsDashesCount.text = "00";
        statsDashesCount.fieldWidth = 400;
        statsDashesCount.color = 0xFFFFFFFF;
        statsDashesCount.updateHitbox();
        statsDashesCount.setPosition(lildeco.x + 35, lildeco.y + 112);
        
        statsAccuracyCount = new FlxText();
        statsAccuracyCount.font = HYPERSPACE_BOLD;
        statsAccuracyCount.size = 38;
        statsAccuracyCount.text = "99.23%";
        statsAccuracyCount.fieldWidth = 400;
        statsAccuracyCount.color = 0xFFFFFFFF;
        statsAccuracyCount.updateHitbox();
        statsAccuracyCount.setPosition(lildeco.x + 35, lildeco.y + 172);
        
        add(botGrid);
        add(bgS);
        add(decoFrame);
        add(resText);
        add(decoSprite);
        add(lildeco);
        add(decoSeparator);
        add(textLevelDisplay);
        add(textLevelArtist);
        add(statsHitsText);
        add(statsDeaths);
        add(statsDashes);
        add(statsAccuracy);
        add(pressEnter);
        add(statsHitCount);
        add(badgeRank);
        add(statsDeathCount);
        add(statsDashesCount);
        add(statsAccuracyCount);
        
        music = GlobalMixer.music.load("assets/embed/music/80s_tilt.ogg");
        
        Conductor.changeBPM(128);
        
        if (music != null)
            if (!music.playing)
            {
                music.play();
                music.looped = true;
            }
            
        FlxG.camera.follow(cameraObject, LOCKON, 1);
    }
    
    override function update(elapsed:Float)
    {
        if (music != null)
            Conductor.songPosition = music.time;
            
        super.update(elapsed);
        var step:Float = SPEED * elapsed;
        botGrid.scrollY -= step;
        
        cameraObject.y = FlxMath.lerp(cameraObject.y, cameraObject.screenCenter().y, 0.067);
        FlxG.camera.zoom = FlxMath.lerp(FlxG.camera.zoom, 1, 0.067);
        badgeRank.y = FlxMath.lerp(badgeRank.y, 152, 0.067);
        
        updateSpritesShake([badgeRank], elapsed);
    }
    
    override function onBeatHit()
    {
        beatCount++;
        
        // if (beatCount == 15) {}
        // showStatsDisplay();
        
        if (beatCount >= 31)
        {
            shakeAngle(0.3, beatCount >= 47 ? 6 : 2);
            FlxG.camera.zoom = 1.02;
        }
        
        badgeRank.y -= beatCount >= 20 ? 8 : 3;
        
        cameraObject.y += beatCount >= 47 ? 10 : 4;
    }
    
    inline function shakeAngle(duration:Float, intensity:Float)
    {
        cameraShake.duration = duration;
        cameraShake.time = duration;
        cameraShake.intensity = intensity;
    }
    
    inline function updateSpritesShake(spr:Array<FlxSprite>, elapsed:Float)
    {
        if (spr.length <= 0)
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
