package states;

import flixel.FlxObject;
import flixel.math.FlxMath;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxTimer;
import core.Conductor;
import flixel.sound.FlxSound;
import flixel.system.FlxAssets.FlxSoundAsset;
import core.save.UserPreferences;
import core.Global;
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

class LevelEndState extends MusicSyncedState
{
    var platformSprite:FlxSprite;
    var player:Player;
    var levelStatsDisplay:LevelStatsDisplay;
    
    var cameraObject:FlxObject;
    
    var gameCam:FlxCamera;
    // var hudCam:FlxCamera;
    var cameraBeatTween:FlxTween;
    
    var shakeCape:CapeShake = {
        time: 0,
        duration: 0,
        intensity: 0,
        baseAngle: 0,
    };
    
    var objCenterY:Float;
    
    var music:FlxSound;
    
    var hitCount:Int = 0;
    var statsDisplayShown:Bool = false;
    
    override function create()
    {
        super.create();
        
        cameraObject = new FlxObject();
        cameraObject.screenCenter();
        objCenterY = cameraObject.screenCenter().y;
        
        gameCam = new FlxCamera();
        FlxG.cameras.add(gameCam, true);
        
        platformSprite = new FlxSprite();
        platformSprite.loadGraphic("assets/images/game/platform.png");
        platformSprite.updateHitbox();
        platformSprite.y = (FlxG.height - platformSprite.height * 0.5) + 64;
        platformSprite.immovable = true;
        platformSprite.screenCenter(X);
        platformSprite.cameras = [gameCam];
        
        add(platformSprite);
        
        player = new Player();
        player.screenCenter();
        player.y = platformSprite.y - player.hitbox.height;
        player.hitbox.setPosition(player.x, player.y);
        player.cameras = [gameCam];
        player.particleEmitter.cameras = [gameCam];
        add(player);
        
        levelStatsDisplay = new LevelStatsDisplay();
        levelStatsDisplay.visible = false;
        levelStatsDisplay.y += 200;
        add(levelStatsDisplay);
        
        var particleEnd:EndingLevelParticles = new EndingLevelParticles(0, FlxG.height);
        particleEnd.play();
        add(particleEnd);
        
        music = GlobalMixer.music.load("assets/embed/music/80s_tilt.ogg");
        GlobalMixer.music.volume = UserPreferences.musicVolume;
        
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
        });
        
        FlxG.camera.fade(FlxColor.WHITE, 0.5, false);
        
        gameCam.follow(cameraObject, LOCKON, 1);
    }
    
    function returnToMenu(openLevelSelect:Bool):Void
    {
        gameCam.fade(FlxColor.BLACK, 0.4, false, () -> FlxG.switchState(() -> new MainMenuState(openLevelSelect)));
    }
    
    override function update(elapsed:Float)
    {
        if (music != null)
            Conductor.songPosition = music.time;
            
        super.update(elapsed);
        
        player.updatePlayer(elapsed);
        FlxG.collide(player.hitbox, platformSprite);
        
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
        
        if (hitCount == 15)
            showStatsDisplay();
            
        if (hitCount >= 31)
        {
            shakeAngle(0.3, hitCount >= 47 ? 6 : 2);
            if (hitCount >= 47)
                cameraObject.y += 10;
        }
    }
    
    function showStatsDisplay()
    {
        if (statsDisplayShown)
            return;
            
        GlobalMixer.sfx.play("assets/sounds/sfx_complete.ogg");
        statsDisplayShown = true;
        levelStatsDisplay.visible = true;
        FlxTween.tween(levelStatsDisplay, {y: -80}, 0.5, {
            ease: FlxEase.backOut,
            onComplete: (_) -> levelStatsDisplay.play()
        });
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
            var decay = Math.max(shakeCape.time / shakeCape.duration, 0); // 1 -> 0
            spr.angle = shakeCape.baseAngle + FlxG.random.float(-1, 1) * shakeCape.intensity * decay;
        }
        else
            spr.angle = shakeCape.baseAngle;
    }
}
