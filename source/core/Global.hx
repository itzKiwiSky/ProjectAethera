package core;

import core.save.UserPreferences;
import flixel.FlxG;
import flixel.sound.FlxSound;

class Global
{
    public static var globalMusic:Null<FlxSound>;
    static var globalMusicPath:Null<String>;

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

        globalMusic = FlxG.sound.load(path);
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
        music.volume = UserPreferences.musicVolume;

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
            globalMusic.fadeIn(duration, 0, UserPreferences.musicVolume);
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
        final path:String = "assets/embed/music/miami_sky.ogg";
        playMenuAudio(path, 133);
    }
}
