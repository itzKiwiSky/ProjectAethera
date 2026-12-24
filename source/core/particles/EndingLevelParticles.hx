package core.particles;

import flixel.FlxSprite;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.FlxG;
import flixel.graphics.FlxGraphic;
import flixel.util.FlxGradient;
import flixel.effects.particles.FlxEmitter;
import flixel.util.FlxColor;
import openfl.display.BlendMode;

class EndingLevelParticles extends FlxTypedGroup<FlxEmitter>
{
    var backGlowEmitter:FlxEmitter;
    var frontGlowEmitter:FlxEmitter;
    
    public function new(x:Float = 0, y:Float = 0)
    {
        super();
        
        backGlowEmitter = new FlxEmitter(x, y, 300);
        backGlowEmitter.loadParticles(FlxGraphic.fromBitmapData(FlxGradient.createGradientBitmapData(128, 512, [FlxColor.TRANSPARENT, FlxColor.WHITE])), 300);
        backGlowEmitter.launchMode = FlxEmitterMode.SQUARE;
        backGlowEmitter.width = FlxG.width;
        backGlowEmitter.height = 0;
        backGlowEmitter.speed.set(15, 60, 0, 0);
        backGlowEmitter.launchAngle.set(-110, -70);
        backGlowEmitter.lifespan.set(0.6, 2.1);
        backGlowEmitter.alpha.set(1, 1, 0, 0);
        backGlowEmitter.scale.set(0.4, 0.4, 0.75, 0.75, 0, 0, 0, 0);
        backGlowEmitter.color.set(0xFFFFFFFF, 0xFFFFFFFF, 0xFFFFFFFF, 0xFFFFFFFF);
        backGlowEmitter.acceleration.set(0, -40);
        backGlowEmitter.blend = BlendMode.ADD;
        add(backGlowEmitter);
        
        frontGlowEmitter = new FlxEmitter(x, y, 300);
        frontGlowEmitter.makeParticles(8, 8, FlxColor.WHITE, 300);
        frontGlowEmitter.launchMode = FlxEmitterMode.SQUARE;
        frontGlowEmitter.width = FlxG.width;
        frontGlowEmitter.height = 0;
        frontGlowEmitter.speed.set(0, 0, 0, 0);
        frontGlowEmitter.launchAngle.set(0, 0);
        frontGlowEmitter.lifespan.set(0.6, 1.4);
        frontGlowEmitter.alpha.set(1, 1, 0, 0);
        frontGlowEmitter.scale.set(1.55, 1.55, 2.6, 2.6, 0, 0, 0, 0);
        frontGlowEmitter.color.set(0xFFFFFFFF, 0xFFFFFFFF, 0xFFFFFFFF, 0xFFFFFFFF);
        frontGlowEmitter.acceleration.set(0, -190);
        frontGlowEmitter.angularVelocity.set(0, 70);
        frontGlowEmitter.blend = BlendMode.ADD;
        add(frontGlowEmitter);
    }
    
    public inline function play():Void
    {
        backGlowEmitter.start(false, 0.02, 0);
        frontGlowEmitter.start(false, 0.048, 0);
    }
    
    public inline function setAlpha(alpha:Float = 1)
    {
        for (emitter in [frontGlowEmitter, backGlowEmitter])
            emitter.forEachAlive((spr:FlxSprite) -> spr.alpha = alpha);
    }
}
