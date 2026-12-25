package core;

import flixel.FlxG;
import flixel.math.FlxMath;
import flixel.sound.FlxSound;
import flixel.sound.FlxSoundGroup as FlixelSoundGroup;
import flixel.system.FlxAssets.FlxSoundAsset;

class SoundGroup
{
    public final name:String;
    public var parent(default, null):Null<SoundGroup>;
    public var volume(get, set):Float;
    public var muted(get, set):Bool;
    public var effectiveVolume(default, null):Float = 1;
    public var effectiveMuted(default, null):Bool = false;
    
    var _volume:Float = 1;
    var _muted:Bool = false;
    var children:Array<SoundGroup> = [];
    
    public final flixelGroup:FlixelSoundGroup;
    
    public function new(name:String, ?parent:SoundGroup, volume:Float = 1)
    {
        this.name = name;
        this.parent = parent;
        this.flixelGroup = new FlixelSoundGroup();
        this.volume = volume;
        
        if (parent != null)
            parent.children.push(this);
    }
    
    public function createChild(name:String, volume:Float = 1):SoundGroup
    {
        return new SoundGroup(name, this, volume);
    }
    
    public function load(asset:FlxSoundAsset, allowCache:Bool = true):FlxSound
    {
        return FlxG.sound.create(asset, flixelGroup, allowCache).setup(1, false, false);
    }
    
    public function play(asset:FlxSoundAsset, volume:Float = 1, looped:Bool = false, autoDestroy:Bool = true, ?onComplete:() -> Void):FlxSound
    {
        return FlxG.sound.play(asset, volume, looped, flixelGroup, autoDestroy, onComplete);
    }
    
    function get_volume():Float
    {
        return _volume;
    }
    
    function set_volume(value:Float):Float
    {
        _volume = FlxMath.bound(value, 0, 1);
        refreshTree();
        return _volume;
    }
    
    function get_muted():Bool
    {
        return _muted;
    }
    
    function set_muted(value:Bool):Bool
    {
        _muted = value;
        refreshTree();
        return _muted;
    }
    
    function refreshTree():Void
    {
        effectiveVolume = _volume * (parent == null ? 1 : parent.effectiveVolume);
        effectiveMuted = _muted || (parent != null && parent.effectiveMuted);
        
        flixelGroup.volume = effectiveVolume;
        flixelGroup.muted = effectiveMuted;
        
        for (child in children)
            child.refreshTree();
    }
}
