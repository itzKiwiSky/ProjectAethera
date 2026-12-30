package core;

import flixel.FlxG;
import core.Global.GlobalMixer;
import core.save.UserPreferences;
import flixel.sound.FlxSound;

class GlobalMixer
{
    public static final master:SoundGroup = new SoundGroup("Master");
    public static final music:SoundGroup = master.createChild("Music");
    public static final sfx:SoundGroup = master.createChild("SFX");
    
    public static function init():Void
    {
        // o único master é o nosso
        FlxG.sound.volume = 1;
        FlxG.sound.muted = false;
        
        // som tocado sem grupo cai na árvore
        FlxG.sound.defaultMusicGroup = music.flixelGroup;
        FlxG.sound.defaultSoundGroup = sfx.flixelGroup;
        
        applyPreferences();
    }
    
    public static function applyPreferences():Void
    {
        master.volume = UserPreferences.masterVolume;
        music.volume = UserPreferences.musicVolume;
        sfx.volume = UserPreferences.sfxVolume;
    }
}

class Global
{
    public static var globalMusic:Null<FlxSound>;
    static var globalMusicPath:Null<String>;
    
    public static inline final NEXA_BOLD:String = "assets/embed/fonts/nexa_bold.otf";
    public static inline final NEXA_LIGHT:String = "assets/embed/fonts/nexa_light.otf";
    
    /**
     * Create the persistent menu music sound.
     * @param path the audio path
     */
    public static function tryCreateMusicInstance(path:String):Void
    {
        if (globalMusic != null && globalMusicPath == path)
            return;
            
        if (globalMusic != null)
        {
            globalMusic.stop();
            globalMusic.destroy();
        }
        
        globalMusic = GlobalMixer.music.load(path);
        globalMusic.persist = true;
        globalMusicPath = path;
    }
    
    /**
     * Plays a song on menu based on the path, 
     * @param path the audio path
     * @param bpm the song BPM
     */
    public static function playMenuAudio(path:String, bpm:Float):Void
    {
        tryCreateMusicInstance(path);
        
        final music:FlxSound = globalMusic;
        music.persist = true;
        music.looped = true;
        if (!music.playing)
            music.play();
            
        Conductor.changeBPM(bpm);
    }
    
    public static function pauseMenuAudio():Void
    {
        if (globalMusic != null && globalMusic.playing)
            globalMusic.pause();
    }
    
    public static function fadeOutMenuAudio(duration:Float):Void
    {
        if (globalMusic != null && globalMusic.playing)
            globalMusic.fadeOut(duration);
    }
    
    public static function fadeInMenuAudio(duration:Float):Void
    {
        if (globalMusic != null)
            globalMusic.fadeIn(duration, 0, 1);
    }
    
    public static function syncConductorToMenuAudio():Void
    {
        if (globalMusic != null)
            Conductor.songPosition = globalMusic.time;
    }
    
    /**
     * Plays the default song on menu, helper function around `playMenuAudio`
     */
    public static function playDefaultMenuSong()
    {
        final path:String = "assets/embed/music/alienation.ogg";
        playMenuAudio(path, 133);
    }
}
