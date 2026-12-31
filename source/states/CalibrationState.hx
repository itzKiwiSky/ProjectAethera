package states;

import objects.menu.levelend.LevelEndTransition;
import core.save.UserPreferences;
import core.Conductor;
import core.Global.GlobalMixer;
import flixel.sound.FlxSound;
import core.MusicSyncedState;

class CalibrationState extends MusicSyncedState
{
    var music:FlxSound;
    
    override function create()
    {
        super.create();
        
        music = GlobalMixer.music.load("assets/music/rhythm_factory_loop.ogg");
        music.volume = UserPreferences.musicVolume;
        Conductor.changeBPM(100);
        
        var transition:LevelEndTransition = new LevelEndTransition();
        transition.onEnd = () -> {}
    }
    
    override function update(elapsed:Float)
    {
        super.update(elapsed);
    }
}
