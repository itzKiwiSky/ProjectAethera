package states;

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
        
        Conductor.changeBPM(192);
    }
    
    override function update(elapsed:Float)
    {
        super.update(elapsed);
    }
}
