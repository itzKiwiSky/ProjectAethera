package states;

import flixel.graphics.frames.FlxAtlasFrames;
import flixel.group.FlxSpriteGroup.FlxTypedSpriteGroup;
import flixel.FlxObject;
import flixel.math.FlxMath;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import core.Conductor;
import flixel.sound.FlxSound;
import core.Global.GlobalMixer;
import objects.core.LevelStatsDisplay;
import core.particles.EndingLevelParticles;
import flixel.FlxG;
import flixel.util.FlxColor;
import flixel.FlxCamera;
import objects.core.Player;
import flixel.FlxSprite;
import core.MusicSyncedState;

typedef CapeShake =
{
    var time:Float;
    var duration:Float;
    var intensity:Float;
    var baseAngle:Float;
}

class LevelEndStateOld extends MusicSyncedState
{
    var cameraObject:FlxObject;
    
    var cameraBeatTween:FlxTween;
    
    var shakeCape:CapeShake = {
        time: 0,
        duration: 0,
        intensity: 0,
        baseAngle: 0,
    };
    
    var objCenterY:Float;
    
    var decoFrame:FlxSprite;
    var pressEnter:FlxSprite;
    var deco:FlxSprite;
    var sepDeco:FlxSprite;
    
    var music:FlxSound;
    
    var hitCount:Int = 0;
    var statsDisplayShown:Bool = false;
    
    var hits:Int = 0;
    var deaths:Int = 0;
    var dashes:Int = 0;
    var accuracy:Float = 0;
    
    public function new(hits:Int, deaths:Int, dashes:Int)
    {
        super();
        this.hits = hits;
        this.deaths = deaths;
        this.dashes = dashes;
        this.accuracy = 100;
    }
    
    override function create()
    {
        super.create();
        
        cameraObject = new FlxObject();
        cameraObject.screenCenter();
        objCenterY = cameraObject.screenCenter().y;
        
        var particleEnd:EndingLevelParticles = new EndingLevelParticles(0, FlxG.height);
        particleEnd.play();
        add(particleEnd);
        
        music = GlobalMixer.music.load("assets/embed/music/80s_tilt.ogg");
        
        Conductor.changeBPM(128);
        
        if (music != null)
            if (!music.playing)
            {
                music.play();
                music.looped = true;
            }
            
        decoFrame = new FlxSprite(-26, -15);
        decoFrame.loadGraphic("assets/images/deco_frame.png");
        add(decoFrame);
        
        pressEnter = new FlxSprite(200, 510);
        pressEnter.loadGraphic("assets/images/press_enter.png");
        pressEnter.updateHitbox();
        add(pressEnter);
        
        deco = new FlxSprite(833, 248);
        deco.frames = FlxAtlasFrames.fromSparrow("assets/images/separators.png", "assets/images/separators.xml");
        deco.animation.addByPrefix("lil_deco", "lil_deco", 0, true);
        deco.animation.addByPrefix("separator", "separator", 0, true);
        deco.animation.play("lil_deco");
        deco.updateHitbox();
        add(deco);
        
        sepDeco = new FlxSprite(568, 136);
        sepDeco.frames = FlxAtlasFrames.fromSparrow("assets/images/separators.png", "assets/images/separators.xml");
        sepDeco.animation.addByPrefix("lil_deco", "lil_deco", 0, true);
        sepDeco.animation.addByPrefix("separator", "separator", 0, true);
        sepDeco.animation.play("separator");
        sepDeco.updateHitbox();
        add(sepDeco);
        
        /*music = GlobalMixer.music.load("assets/embed/music/80s_tilt.ogg");
            Conductor.changeBPM(128);

            if (!music.playing)
            {
                music.play();
                music.looped = true;
            }

            LevelStatsDisplay.onEnd = () ->
            {
                FlxTween.num(1, 0, 0.5, null, (n:Float) ->
                {
                    if (music != null)
                        music.pitch = n;
                        
                    if (music != null)
                        if (music.pitch <= 0)
                            music.stop();
                            
                    FlxG.camera.fade(FlxColor.BLACK, 0.5, false, () -> returnToMenu(true));
                });
            };

            FlxTimer.wait(2, () ->
            {
                FlxTween.num(0, 1, 0.4, null, (n:Float) -> particleEnd.setAlpha(n));
                particleEnd.play();
        });*/
        
        FlxG.camera.follow(cameraObject, LOCKON, 1);
    }
    
    inline function returnToMenu(openLevelSelect:Bool):Void
        FlxG.camera.fade(FlxColor.BLACK, 0.4, false, () -> FlxG.switchState(() -> new MainMenuState(openLevelSelect)));
        
    override function update(elapsed:Float)
    {
        if (music != null)
            Conductor.songPosition = music.time;
            
        super.update(elapsed);
        
        cameraObject.y = FlxMath.lerp(cameraObject.y, cameraObject.screenCenter().y, 0.067);
        
        /*if (shakeCape.time > 0)
            {
                shakeCape.time -= elapsed;
                var decay = Math.max(shakeCape.time / shakeCape.duration, 0); // 1 -> 0
                levelStatsDisplay.angle = shakeCape.baseAngle + FlxG.random.float(-1, 1) * shakeCape.intensity * decay;
            }
            else
                levelStatsDisplay.angle = shakeCape.baseAngle; */
        
        FlxG.watch.add(this, "hitCount", "Beats");
    }
    
    override function onBeatHit()
    {
        hitCount++;
        
        if (hitCount == 15) {}
        // showStatsDisplay();
        
        if (hitCount >= 31)
        {
            shakeAngle(0.3, hitCount >= 47 ? 6 : 2);
            if (hitCount >= 47)
                cameraObject.y += 10;
        }
    }
    
    public function shakeAngle(duration:Float, intensity:Float)
    {
        shakeCape.duration = duration;
        shakeCape.time = duration;
        shakeCape.intensity = intensity;
    }
    
    public function updateShake(spr:FlxSprite, elapsed:Float)
    {
        if (shakeCape.time > 0)
        {
            shakeCape.time -= elapsed;
            var decay:Float = Math.max(shakeCape.time / shakeCape.duration, 0); // 1 -> 0
            spr.angle = shakeCape.baseAngle + FlxG.random.float(-1, 1) * shakeCape.intensity * decay;
        }
        else
            spr.angle = shakeCape.baseAngle;
    }
}

class TransitionScreen extends FlxTypedSpriteGroup<FlxSprite>
{
    static inline final TILE_SIZE:Int = 32;
    
    public var onEnd:Void->Void;
    
    public function new()
    {
        super();
        
        for (y in 0...Std.int(FlxG.height / TILE_SIZE))
        {
            for (x in 0...Std.int(FlxG.width / TILE_SIZE))
            {
                var tile:FlxSprite = new FlxSprite();
                if (FlxG.bitmap.checkCache("1x1px"))
                    tile.loadGraphic(FlxG.bitmap.get("1x1px"));
                else
                    tile.makeGraphic(1, 1, FlxColor.WHITE, false, "1x1px");
                tile.setGraphicSize(TILE_SIZE, TILE_SIZE);
                tile.updateHitbox();
                add(tile);
            }
        }
    }
    
    public function playTransition() {}
}
