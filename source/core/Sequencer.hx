package core;

typedef Action = Void->Void;

typedef ActionEntry =
{
    var time:Float;
    var action:Action;
}

class Sequencer
{
    public var isRunning:Bool = false;
    
    var queue:Array<ActionEntry> = [];
    var time:Float = 0;
    
    public inline function new()
        clear();
        
    public inline function add(time:Float, action:Action):Sequencer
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
    
    public function update(elapsed:Float):Void
    {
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
}
