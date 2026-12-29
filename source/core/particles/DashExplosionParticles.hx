package core.particles;

import flixel.effects.particles.FlxEmitter;
import flixel.util.FlxColor;
import openfl.display.BlendMode;

class DashExplosionParticles extends FlxEmitter
{
    public function new(x:Float = 0, y:Float = 0)
    {
        super(x, y, 150);
        makeParticles(8, 8, FlxColor.WHITE, 150);
        launchMode = FlxEmitterMode.CIRCLE;
        speed.set(100, 300, 0, 20);
        launchAngle.set(-180, 180);
        lifespan.set(0.5, 1.1);
        alpha.set(1, 1, 0, 0);
        scale.set(1.5, 1.5, 2.5, 2.5, 0, 0, 0.3, 0.3);
        color.set(0xFFFFFFFF, 0xFFFFFFFF, 0xFF00CCFF, 0xFF00CCFF);
        drag.set(120, 120);
        blend = BlendMode.ADD;
    }
    
    public function play(?px:Float, ?py:Float):Void
    {
        if (px != null)
            x = px;
        if (py != null)
            y = py;
        start(true, 0, 15);
    }
}
