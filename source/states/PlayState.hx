package states;

import core.Global;
import core.save.UserPreferences;
import core.particles.EndingLevelParticles;
import objects.core.LevelDisplayName;
import objects.core.LevelStatsDisplay;
import core.Global.GlobalMixer;
import flixel.util.FlxTimer;
import states.substates.PausedSubstate;
import flixel.FlxObject;
import objects.core.Player;
import states.substates.GameOverSubstate;
import core.shaders.GrayscaleShader;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import openfl.filters.ShaderFilter;
import core.shaders.GlowShader;
import flixel.FlxCamera;
import flixel.util.FlxColor;
import openfl.media.Sound;
import haxe.io.Path;
import core.utils.Paths;
import core.managers.ActorManager;
import core.Conductor;
import core.LevelRuntime;
import core.MusicSyncedState;
import core.level.Level;
import core.level.Level.LevelData;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.math.FlxMath;
import flixel.sound.FlxSound;
import ui.GameUIButton;

class PlayState extends MusicSyncedState
{
    public static var levelName:String = "turn_around";
    public static var needRestart:Bool = false;
    
    public var onBeforeSongStart:Null<Void->Void> = null;
    public var onSongStart:Null<Void->Void> = null;
    public var onSongEnd:Null<Void->Void> = null;
    
    var levelPath:String = "";
    var playtestData:Null<LevelData>;
    var playtestMode:Bool = false;
    var playtestStartTime:Float = 0;
    var gameplayStopped:Bool = false;
    var music:Null<FlxSound>;
    var playtestMusicAsset:Null<Sound>;
    var songStartTime:Float = 0;
    var songEndTime:Float = 0;
    var songStartPending:Bool = false;
    var songEndTransitionStarted:Bool = false;
    var songEnded:Bool = false;
    var songEndColorProgress:Float = 0;
    var songEndBackgroundColor:FlxColor = FlxColor.WHITE;
    var songEndPlatformColor:FlxColor = FlxColor.WHITE;
    var player:Player;
    var platformSprite:FlxSprite;
    var background:FlxSprite;
    var runtime:LevelRuntime;
    var gameCam:FlxCamera;
    var hudCam:FlxCamera;
    var returnButton:GameUIButton;
    var objectEditorButton:GameUIButton;
    var cameraMotionTime:Float = 0;
    var shownLevelName:Bool = false;
    
    var levelStatsDisplay:LevelStatsDisplay;
    var levelNameDisplay:LevelDisplayName;
    var levelNameCloseTimer:FlxTimer;
    var particleEnd:EndingLevelParticles;
    
    @:access(PausedSubstate)
    var isPaused:Bool = false;
    
    static inline var CAMERA_SWAY_X:Float = 8;
    static inline var CAMERA_SWAY_Y:Float = 4;
    static inline var SONG_START_DELAY:Float = 0.25;
    static inline var SONG_END_TRANSITION_DURATION:Float = 1;
    
    var cameraObject:FlxObject;
    
    var grayscale:GrayscaleShader;
    
    public function new(?playtestData:LevelData, ?playtestMusicAsset:Sound, playtestStartTime:Float = 0, ?levelPath:String)
    {
        super();
        this.playtestData = playtestData;
        this.playtestMusicAsset = playtestMusicAsset;
        this.playtestStartTime = playtestStartTime;
        this.levelPath = levelPath == null ? "" : levelPath;
        playtestMode = playtestData != null;
        this.shownLevelName = false;
    }
    
    override public function create()
    {
        persistentDraw = persistentUpdate = true;
        
        ActorManager.init();
        ActorManager.randomizePositions = true; // o jogo sempre respeita Random X/Y
        
        cameraObject = new FlxObject();
        cameraObject.screenCenter();
        
        gameCam = new FlxCamera();
        FlxG.cameras.add(gameCam, true);
        
        hudCam = new FlxCamera();
        hudCam.bgColor = FlxColor.TRANSPARENT;
        FlxG.cameras.add(hudCam, false);
        
        platformSprite = new FlxSprite();
        platformSprite.loadGraphic("assets/images/game/platform.png");
        platformSprite.updateHitbox();
        platformSprite.y = (FlxG.height - platformSprite.height * 0.5) + 64;
        platformSprite.immovable = true;
        platformSprite.screenCenter(X);
        platformSprite.cameras = [gameCam];
        
        background = new FlxSprite();
        background.makeGraphic(FlxG.width, FlxG.height, FlxColor.TRANSPARENT);
        background.updateHitbox();
        background.scrollFactor.set(0.5, 0.5);
        background.screenCenter();
        background.cameras = [gameCam];
        
        player = new Player();
        player.canMove = true;
        player.resetStats();
        setDefaultPlayerPosition();
        player.cameras = [gameCam];
        player.particleEmitter.cameras = [gameCam];
        
        // os efeitos precisam existir antes do load, é o que registra bg_color, camera_zoom...
        runtime = new LevelRuntime(background, platformSprite, gameCam);
        
        ActorManager.defaultCamera = gameCam;
        
        add(background);
        add(player);
        add(player.particleEmitter);
        add(platformSprite);
        add(runtime.active);
        
        #if EDITOR_ALLOWED
        if (playtestMode)
        {
            returnButton = new GameUIButton(8, 8, "Back to editor", returnToEditor, 144, 28);
            returnButton.cameras = [hudCam];
            returnButton.bg.cameras = [hudCam];
            returnButton.text.cameras = [hudCam];
            returnButton.broadcastButtonEvent = false;
            add(returnButton);
        }
        #end
        
        background.updateHitbox();
        
        FlxG.worldBounds.set(-128, 0, FlxG.width + 256, FlxG.height + 32);
        
        updateCameraTarget();
        
        grayscale = new GrayscaleShader(0);
        gameCam.follow(cameraObject, LOCKON, 1);
        var glow:GlowShader = new GlowShader(0.0025, 0.16, 0.14, 0xFFFFFFFF);
        gameCam.filters = [new ShaderFilter(glow), new ShaderFilter(grayscale)];
        
        player.onKill = () ->
        {
            if (playtestMode)
            {
                gameplayStopped = true;
                songStartPending = false;
                player.active = false;
                runtime.active.active = false;
                if (music != null)
                    music.stop();
                return;
            }
            
            if (music == null)
            {
                openSubState(new GameOverSubstate());
                return;
            }
            
            songStartPending = false;
            
            FlxTween.tween(grayscale, {strength: 1}, 0.75, {
                ease: FlxEase.sineOut,
                type: ONESHOT,
            });
            
            final deathTime:Float = music.time;
            music.pause();
            FlxTimer.wait(0.35, () ->
            {
                if (music == null)
                    return;
                    
                final rewindTo:Float = Math.max(songStartTime, deathTime - 5000);
                music.pitch = 0.5;
                music.play();
                FlxTween.tween(music, {pitch: 3}, 4, {
                    ease: FlxEase.quadIn,
                    type: ONESHOT,
                });
                FlxTween.num(deathTime, rewindTo, 4, {
                    ease: FlxEase.quadIn,
                    onComplete: (t:FlxTween) ->
                    {
                        if (music == null)
                            return;
                            
                        music.time = songStartTime;
                        Conductor.songPosition = songStartTime;
                        needRestart = true;
                    },
                }, (n:Float) ->
                    {
                        music.time = n;
                        Conductor.songPosition = n;
                    });
            });
        }
        
        final loadedLevel:LevelData = reloadLevelData();
        
        levelNameDisplay = new LevelDisplayName(loadedLevel.meta.title, loadedLevel.meta.artist);
        levelNameDisplay.cameras = [hudCam];
        levelNameDisplay.setPosition(20, 60);
        add(levelNameDisplay);
        
        levelStatsDisplay = new LevelStatsDisplay();
        levelStatsDisplay.visible = false;
        levelStatsDisplay.y += 200;
        add(levelStatsDisplay);
        
        particleEnd = new EndingLevelParticles(0, FlxG.height);
        add(particleEnd);
        
        onSongStart = () ->
        {
            if (!shownLevelName)
            {
                if (!levelNameDisplay.alive)
                    levelNameDisplay.revive();
                levelNameDisplay.play(() -> levelNameCloseTimer = FlxTimer.wait(2, () -> levelNameDisplay.close(() -> levelNameDisplay.kill())));
                
                shownLevelName = true;
            }
        };
        
        onSongEnd = () ->
        {
            LevelStatsDisplay.deaths = player.sessionDeaths;
            LevelStatsDisplay.hits = player.sessionHits;
            
            FlxG.save.data.stats.deaths += player.sessionDeaths;
            FlxG.save.data.stats.hits += player.sessionHits;
            
            FlxTimer.wait(0.75, () ->
            {
                // FlxTween.num(0, 1, 0.4, null, (n:Float) -> particleEnd.setAlpha(n));
                // levelStatsDisplay.visible = true;
                // FlxTween.tween(levelStatsDisplay, {y: -80}, 0.5, {ease: FlxEase.backOut, onComplete: (_) -> levelStatsDisplay.play()});
                // particleEnd.play();
                // GlobalMixer.sfx.play("assets/sounds/sfx_complete.ogg");
                
                setDefaultPlayerPosition();
                player.canMove = false;
                
                animateExit();
            });
            
            FlxG.save.flush();
            
            trace("Level Ended");
            
            FlxTween.color(platformSprite, 0.4, platformSprite.color, FlxColor.WHITE);
            FlxTween.color(background, 0.4, background.color, FlxColor.BLACK);
            gameCam.targetOffset.set(0, 0);
            FlxTween.num(gameCam.angle, 0, 0.4, null, (n:Float) -> gameCam.angle = n);
            FlxTween.num(gameCam.zoom, 1, 0.4, null, (n:Float) -> gameCam.zoom = n);
        }
        
        FlxG.camera.fade(FlxColor.BLACK, 1, true);
        
        super.create();
    }
    
    function animateExit()
    {
        player.canMove = false;
        
        final startY:Float = player.y;
        final startAngle:Float = player.angle;
        final destino:Float = -48; // logo acima da tela
        var playingSFX:Bool = false;
        
        var bgSprite:FlxSprite = new FlxSprite();
        if (FlxG.bitmap.checkCache("1x1px"))
            bgSprite.loadGraphic(FlxG.bitmap.get("1x1px"));
        else
            bgSprite.makeGraphic(1, 1, FlxColor.WHITE, false, "1x1px");
        bgSprite.setGraphicSize(FlxG.width, FlxG.height);
        bgSprite.updateHitbox();
        bgSprite.screenCenter();
        bgSprite.color = FlxColor.WHITE;
        bgSprite.alpha = 0;
        add(bgSprite);
        
        FlxTween.num(0, 1, 2, {
            ease: FlxEase.expoIn,
            onComplete: (_) -> FlxG.switchState(() -> new LevelEndState()),
        }, (v:Float) ->
            {
                player.y = startY + (destino - startY) * v;
                player.angle = startAngle + (destino - player.y) * v;
                player.hitbox.setPosition(player.x, player.y);
                bgSprite.alpha = v;
                GlobalMixer.sfx.volume = UserPreferences.sfxVolume;
                if (!playingSFX)
                {
                    GlobalMixer.sfx.play("assets/sounds/sfx_suspense_end.ogg", true);
                    playingSFX = true;
                }
            });
    }
    
    inline function setDefaultPlayerPosition()
    {
        player.screenCenter(X);
        player.y = platformSprite.y - player.hitbox.height;
        player.hitbox.setPosition(player.x, player.y);
    }
    
    function updateBackground(id:Int)
    {
        background.loadGraphic('assets/images/backgrounds/game_bg${StringTools.lpad(Std.string(id), "0", 2)}.png');
        background.setGraphicSize(FlxG.width * 1.2, FlxG.height * 1.2);
        background.updateHitbox();
        background.screenCenter();
    }
    
    function reloadLevelData():LevelData
    {
        var levelDir:String = levelPath == "" ? "" : Path.directory(levelPath);
        var level:LevelData;
        if (playtestData != null)
            level = playtestData;
        else if (levelPath != "")
            level = Level.load(levelPath);
        else
        {
            final packagedLevel:Null<LevelData> = Level.loadBuiltinPackage(levelName);
            if (packagedLevel != null)
            {
                level = packagedLevel;
                levelDir = 'builtin_level:$levelName';
            }
            else
                level = Level.loadJsonData(Paths.loadLevelData('builtin:$levelName.json'), true);
        }
        
        runtime.load(level);
        Conductor.changeBPM(level.meta.bpm ?? 110);
        
        if (level.meta.backgroundID > 0)
            updateBackground(level.meta.backgroundID);
            
        if (playtestMode)
        {
            if (playtestMusicAsset != null)
            {
                music = GlobalMixer.music.load(playtestMusicAsset);
                configureSongRange(level.meta.songStarting ?? 0, level.meta.songEnding ?? -1);
                var startAt:Float = FlxMath.bound(playtestStartTime, songStartTime, songEndTime);
                startSong(startAt);
            }
            else
                Conductor.songPosition = playtestStartTime;
            return level;
        }
        
        var ref:String = Paths.songRef(level.meta.songFilename);
        var sound:Sound = Paths.loadSong(ref, levelDir);
        if (sound != null)
        {
            music = GlobalMixer.music.load(sound);
            configureSongRange(level.meta.songStarting ?? 0, level.meta.songEnding ?? -1);
            startSong(songStartTime);
        }
        else if (level.meta.songFilename != null && level.meta.songFilename != "")
            trace('Level audio not found: ref="$ref", searched "${Paths.resolve(ref, levelDir)}".');
            
        return level;
    }
    
    function configureSongRange(configuredStart:Float, configuredEnd:Float)
    {
        songStartTime = FlxMath.bound(configuredStart, 0, music.length);
        songEndTime = configuredEnd < 0 ? music.length : FlxMath.bound(configuredEnd, songStartTime, music.length);
        music.onComplete = () -> finishSong();
    }
    
    function startSong(startAt:Float)
    {
        songStartPending = true;
        songEndTransitionStarted = false;
        songEnded = false;
        runtime.active.active = true;
        songEndColorProgress = 0;
        Conductor.songPosition = startAt;
        runtime.update(startAt);
        gameCam.targetOffset.set(runtime.cameraOffsetX, runtime.cameraOffsetY);
        if (onBeforeSongStart != null)
            onBeforeSongStart();
        FlxTimer.wait(SONG_START_DELAY, () ->
        {
            if (!songStartPending || music == null)
                return;
                
            songStartPending = false;
            Conductor.songPosition = startAt;
            music.play(true, startAt, songEndTime);
            if (onSongStart != null)
                onSongStart();
        });
    }
    
    function finishSong(?tween:FlxTween):Void
    {
        if (songEnded)
            return;
            
        songEndTransitionStarted = true;
        songEnded = true;
        songStartPending = false;
        runtime.active.active = false;
        Conductor.songPosition = songEndTime;
        
        if (music != null)
        {
            if (music.fadeTween != null)
                music.fadeTween.cancel();
            if (music.playing)
                music.pause();
            music.time = songEndTime;
        }
        
        applySongEndColors();
        if (onSongEnd != null)
            onSongEnd();
    }
    
    override public function update(elapsed:Float)
    {
        if (playtestMode && gameplayStopped)
        {
            super.update(elapsed);
            return;
        }
        
        #if EDITOR_ALLOWED
        player.invencible = playtestMode;
        if (playtestMode)
            updatePlaytestTimeControls(elapsed);
        #end
        
        if (!isPaused)
        {
            if (music != null)
            {
                if (!songEndTransitionStarted)
                    music.volume = UserPreferences.musicVolume;
                    
                final fadeStartTime:Float = Math.max(songStartTime, songEndTime - SONG_END_TRANSITION_DURATION);
                if (!songStartPending && music.time >= fadeStartTime && !songEndTransitionStarted)
                {
                    songEndTransitionStarted = true;
                    songEndBackgroundColor = background.color;
                    songEndPlatformColor = platformSprite.color;
                    songEndColorProgress = 0;
                    music.fadeOut(SONG_END_TRANSITION_DURATION, 0, finishSong);
                }
                if (!songStartPending && !songEnded)
                    Conductor.songPosition = music.time;
            }
            else if (!playtestMode)
                Conductor.songPosition = music.time;
                
            if (!songStartPending && !songEnded)
            {
                runtime.update(Conductor.songPosition);
                gameCam.targetOffset.set(runtime.cameraOffsetX, runtime.cameraOffsetY);
                if (songEndTransitionStarted && !songEnded)
                {
                    songEndColorProgress = Math.min(1, songEndColorProgress + elapsed / SONG_END_TRANSITION_DURATION);
                    background.color = FlxColor.interpolate(songEndBackgroundColor, FlxColor.BLACK, songEndColorProgress);
                    platformSprite.color = FlxColor.interpolate(songEndPlatformColor, FlxColor.WHITE, songEndColorProgress);
                }
                else if (songEnded)
                    applySongEndColors();
            }
        }
        
        super.update(elapsed);
        
        FlxG.collide(player.hitbox, platformSprite);
        
        runtime.collide(player.hitbox);
        
        if (player.hitbox.y > FlxG.height)
        {
            player.damage();
            setDefaultPlayerPosition();
        }
        
        if (runtime.hits(player.hitbox))
            player.damage();
            
        #if debug
        if (FlxG.keys.justPressed.END || FlxG.keys.justPressed.ONE)
        {
            finishSong();
        }
        
        if (FlxG.keys.justPressed.Q)
        {
            player.health = 0;
            player.damage();
        }
        #end
        
        #if EDITOR_ALLOWED
        if (FlxG.keys.justPressed.SEVEN)
        {
            if (music != null)
                music.stop();
            if (playtestMode)
                returnToEditor();
            else
                FlxG.switchState(() -> new EditorState());
        }
        
        if (playtestMode)
        {
            if (FlxG.keys.justPressed.R)
            {
                if (music != null)
                {
                    music.time = songStartTime;
                    Conductor.songPosition = songStartTime;
                }
            }
        }
        #end
        
        // pause menu with conditional compilation flag //
        if (FlxG.keys.justPressed.ESCAPE && !isPaused #if EDITOR_ALLOWED && !playtestMode #end)
        {
            isPaused = true;
            if (music.playing)
                music.pause();
            openSubState(new PausedSubstate());
        }
        
        if (!isPaused)
            player.updatePlayer(elapsed);
            
        resetLevel();
    }
    
    function applySongEndColors()
    {
        background.color = FlxColor.BLACK;
        platformSprite.color = FlxColor.WHITE;
    }
    
    function updatePlaytestTimeControls(elapsed:Float)
    {
        if (FlxG.keys.justPressed.P && music != null && !songStartPending)
        {
            if (music.playing)
                music.pause();
            else
                music.play(true, Conductor.songPosition);
        }
        
        var direction:Float = (FlxG.keys.pressed.RIGHT ? 1 : 0) - (FlxG.keys.pressed.LEFT ? 1 : 0);
        if (direction == 0)
            return;
            
        var speed:Float = FlxG.keys.pressed.SHIFT ? 5000 : (FlxG.keys.pressed.ALT ? 500 : 1000);
        var currentTime:Float = music == null ? Conductor.songPosition : music.time;
        var maximumTime:Float = music == null ? Math.POSITIVE_INFINITY : songEndTime;
        var newTime:Float = Math.max(songStartTime, Math.min(maximumTime, currentTime + direction * speed * elapsed));
        
        if (music != null)
            music.time = newTime;
        Conductor.songPosition = newTime;
    }
    
    public function resetLevel()
    {
        if (needRestart && !isPaused)
        {
            grayscale.strength = 0;
            if (music != null)
            {
                music.time = songStartTime;
                music.pitch = 1;
                gameCam.zoom = 1;
                gameCam.angle = 0;
                gameCam.targetOffset.set(0, 0);
                if (levelNameCloseTimer != null)
                {
                    levelNameCloseTimer.cancel();
                    levelNameCloseTimer = null;
                }
                levelNameDisplay.resetAnimation();
                shownLevelName = false;
                startSong(songStartTime);
            }
            Conductor.recalculateTimings();
            player.reboot();
            setDefaultPlayerPosition();
            needRestart = false;
        }
    }
    
    function updateCameraTarget()
    {
        var worldCenterX = FlxG.worldBounds.x + FlxG.worldBounds.width * 0.5;
        var worldCenterY = FlxG.worldBounds.y + FlxG.worldBounds.height * 0.5;
        cameraObject.setPosition(worldCenterX - cameraObject.width * 0.5, worldCenterY - cameraObject.height * 0.5);
    }
    
    #if EDITOR_ALLOWED
    function returnToEditor()
    {
        destroyMusic();
        FlxG.switchState(() -> new EditorState());
    }
    #end
    
    function destroyMusic()
    {
        songStartPending = false;
        if (music != null)
        {
            music.stop();
            music.destroy();
            music = null;
        }
    }
    
    override function closeSubState()
    {
        super.closeSubState();
        if (!isPaused)
            return;
            
        isPaused = false;
        if (music != null)
            music.play();
    }
    
    override public function destroy()
    {
        destroyMusic();
        if (runtime != null)
            runtime.clear();
        super.destroy();
    }
    
    override function onBeatHit() {}
}
