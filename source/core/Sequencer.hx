package core;

import flixel.FlxBasic;

typedef Action = Void->Void;

typedef ActionEntry =
{
    var time:Float; // espera, em segundos, depois da ação anterior
    var action:Action;
}

class Sequencer extends FlxBasic
{
    public var isRunning:Bool = false;
    
    var queue:Array<ActionEntry> = [];
    var time:Float = 0;
    
    public function new()
        super();
        
    public function add(time:Float, action:Action):Sequencer
    {
        queue.push({time: time, action: action});
        return this;
    }
    
    public inline function start():Void
        isRunning = true;
        
    public inline function stop():Void
        isRunning = false;
        
    public function clear():Void
    {
        queue = [];
        time = 0;
    }
    
    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);
        
        if (!isRunning || queue.length == 0)
            return;
            
        time += elapsed;
        
        while (queue.length > 0 && time >= queue[0].time)
        {
            var entry = queue.shift();
            time -= entry.time;
            entry.action();
        }
    }
    
    override public function destroy():Void
    {
        clear();
        super.destroy();
    }
}
