package core.save;

typedef PlayerStats =
{
    var jumps:Int;
    var deaths:Int;
    var hits:Int;
    var totalAttemps:Int;
    var stars:Int;
    var falls:Int;
}

@:keep
@:structInit
class UserPreferences
{
    public static var icon:Int = 1;
    public static var frames:Int = 10;
    public static var mapsBeaten:Map<String, Bool> = [];
    
    public static var achievements:Map<String, Bool> = [];
    
    public static var stats:PlayerStats = {
        jumps: 0,
        deaths: 0,
        hits: 0,
        totalAttemps: 0,
        stars: 0,
        falls: 0,
    };
    
    // settings //
    public static var masterVolume:Float = 0.75;
    public static var musicVolume:Float = 0.5;
    public static var sfxVolume:Float = 0.5;
    
    public static var fullscreen:Bool = false;
    public static var shaders:Bool = false;
    
    public static var dashMode:Bool = false;
    public static var vibration:Bool = true;
    
    public static var discordRPC:Bool = true;
}
