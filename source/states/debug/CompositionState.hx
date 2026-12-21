package states.debug;

import core.particles.EndingLevelParticles;
import objects.core.Player;
import flixel.util.FlxColor;
import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;

class CompositionState extends FlxState
{
    var platformSprite:FlxSprite;
    var player:Player;
    
    var gameCam:FlxCamera;
    var hudCam:FlxCamera;
    
    override function create()
    {
        super.create();
        
        gameCam = new FlxCamera();
        FlxG.cameras.add(gameCam, true);
        
        hudCam = new FlxCamera();
        hudCam.bgColor = FlxColor.TRANSPARENT;
        FlxG.cameras.add(hudCam, false);
        
        platformSprite = new FlxSprite();
        platformSprite.loadGraphic("assets/images/game/platform.png");
        platformSprite.updateHitbox();
        platformSprite.y = (FlxG.height - platformSprite.height * 0.5) + 64;
        platformSprite.immovable = true;
        platformSprite.screenCenter(X);
        platformSprite.cameras = [gameCam];
        
        add(platformSprite);
        
        player = new Player();
        player.screenCenter();
        player.y = platformSprite.y - player.hitbox.height;
        player.hitbox.setPosition(player.x, player.y);
        player.cameras = [gameCam];
        player.particleEmitter.cameras = [gameCam];
        
        add(player);
        
        var particleEnd:EndingLevelParticles = new EndingLevelParticles(0, FlxG.height);
        particleEnd.play();
        add(particleEnd);
    }
    
    override function update(elapsed:Float)
    {
        super.update(elapsed);
        
        player.updatePlayer(elapsed);
        FlxG.collide(player.hitbox, platformSprite);
    }
}
