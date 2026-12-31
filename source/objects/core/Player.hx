package objects.core;

import flixel.graphics.FlxGraphic;
import core.Global.GlobalMixer;
import core.particles.DashExplosionParticles;
import flixel.util.FlxSpriteUtil;
import flixel.effects.particles.FlxEmitter;
import flixel.input.gamepad.FlxGamepad;
import core.save.UserPreferences;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.addons.display.FlxPieDial;
import flixel.group.FlxSpriteGroup.FlxTypedSpriteGroup;
import flixel.math.FlxMath;
import flixel.tweens.FlxEase;
import flixel.util.FlxColor;
import openfl.display.BitmapData;
import openfl.geom.Point;

enum abstract DashMode(String) to String
{
    var SHIFT = "shift";
    var DOUBLE_TAP_JUMP = "doubleTapJump";
}

class Player extends FlxTypedSpriteGroup<FlxSprite>
{
    static inline var DASH_SPEED:Float = 1100;
    static inline var DASH_DURATION:Float = 0.14;
    static inline var DASH_INVULNERABILITY_DURATION:Float = 0.22;
    static inline var DASH_COOLDOWN:Float = 0.5;
    static inline var DOUBLE_TAP_WINDOW:Float = 0.3;

    var playerSprite:FlxSprite;
    var playerFadeSprite:FlxSprite;
    var playerFrame:FlxSprite;
    var dialFrame:FlxSprite;
    
    public var hitbox:FlxSprite;
    
    var dialHealth:DamageDial;
    
    public var health:Int = 6;
    public var maxHealth:Int = 6;
    
    var wasHit:Bool = false;
    var hitCooldown:Float = 1.5;
    var cooldown:Float = 0; // 0: o jogador não nasce todo branco
    
    var playerSpeed:Float = 350;
    var playerSize:Int = 48;
    var dashTimer:Float = 0;
    var dashCooldown:Float = 0;
    var dashInvulnerabilityTimer:Float = 0;
    var dashInvencible:Bool = false;
    var dashDirection:Float = 1;
    var facingDirection:Float = 1;
    var jumpTapTimer:Float = 0;

    public var dashMode(default, null):DashMode = DashMode.SHIFT;
    
    public var particleEmitter:FlxEmitter;
    public var dashExplosionParticles:DashExplosionParticles;
    
    public var invencible:Bool = false;
    
    public var canMove:Bool = false;
    
    public var isKilled:Bool = false;
    
    public var playerSkin:Int = 0;
    
    public var onKill:Void->Void;
    
    var activeGamepad:FlxGamepad;
    
    public var sessionDeaths:Int = 0;
    public var sessionHits:Int = 0;
    public var sessionDashes:Int = 0;
    
    public function new()
    {
        super();
        setDashMode(UserPreferences.dashMode ? DashMode.DOUBLE_TAP_JUMP : DashMode.SHIFT);
        
        hitbox = new FlxSprite();
        hitbox.makeGraphic(playerSize, playerSize, FlxColor.TRANSPARENT);
        hitbox.updateHitbox();
        hitbox.acceleration.y = 1100;
        hitbox.maxVelocity.y = 2400;
        add(hitbox);
        
        particleEmitter = new FlxEmitter();
        
        final particleSprite:FlxSprite = new FlxSprite();
        particleSprite.makeGraphic(6, 6, FlxColor.TRANSPARENT);
        
        FlxSpriteUtil.drawCircle(particleSprite, -1, -1, 5, FlxColor.WHITE);
        FlxSpriteUtil.drawCircle(particleSprite, -1, -1, 3, FlxColor.TRANSPARENT);
        
        particleEmitter.loadParticles(particleSprite.graphic, 16);
        particleEmitter.lifespan.set(0.25, 0.5);
        particleEmitter.speed.set(80, 180);
        particleEmitter.launchAngle.set(-180, 180);

        dashExplosionParticles = new DashExplosionParticles();
        
        playerSprite = new FlxSprite();
        updateSkin();
        add(playerSprite);
        
        playerFrame = new FlxSprite();
        playerFrame.loadGraphic('assets/images/game/player_frame.png');
        
        // frames = maxHealth: o frame N mostra N/maxHealth do quadrado preenchido, o frame 0 é o cheio
        dialHealth = new DamageDial(0, 0, Math.floor(playerFrame.frameWidth / 2), FlxColor.BLACK, maxHealth, SQUARE, false, 0);
        dialHealth.setGraphicSize(hitbox.width, hitbox.height);
        dialHealth.updateHitbox();
        add(dialHealth);
        
        dialFrame = new FlxSprite();
        dialFrame.makeGraphic(playerFrame.frameWidth, playerFrame.frameHeight, FlxColor.TRANSPARENT);
        dialFrame.setGraphicSize(hitbox.width, hitbox.height);
        dialFrame.updateHitbox();
        add(dialFrame);
        updateHealthDial(); // vida cheia: o dial começa invisível
        
        playerFadeSprite = new FlxSprite();
        playerFadeSprite.makeGraphic(1, 1, FlxColor.WHITE);
        playerFadeSprite.setGraphicSize(hitbox.width, hitbox.height);
        playerFadeSprite.updateHitbox();
        playerFadeSprite.alpha = 0;
        add(playerFadeSprite);
    }
    
    public function updateSkin()
    {
        playerSprite.loadGraphic('assets/images/skins/char_${UserPreferences.icon}.png');
        playerSprite.setGraphicSize(hitbox.width, hitbox.height);
        playerSprite.updateHitbox();
    }
    
    public function updatePlayer(elapsed:Float)
    {
        hitbox.velocity.x = 0;
        
        if (isKilled)
            return;

        if (dashCooldown > 0)
            dashCooldown = Math.max(0, dashCooldown - elapsed);

        if (dashInvulnerabilityTimer > 0)
        {
            dashInvulnerabilityTimer = Math.max(0, dashInvulnerabilityTimer - elapsed);
            dashInvencible = dashInvulnerabilityTimer > 0;
        }

        if (jumpTapTimer > 0)
            jumpTapTimer = Math.max(0, jumpTapTimer - elapsed);
            
        if (hitbox.isTouching(DOWN) && FlxG.keys.anyPressed([UP, SPACE, Z, W]))
            hitbox.velocity.y = -440;
            
        playerSprite.setPosition(hitbox.x, hitbox.y);
        playerFadeSprite.setPosition(hitbox.x, hitbox.y);
        dialHealth.setPosition(hitbox.x, hitbox.y);
        dialFrame.setPosition(hitbox.x, hitbox.y);
        
        if (cooldown > 0)
            cooldown -= elapsed;
            
        if (wasHit && cooldown <= 0)
            wasHit = false;
            
        playerFadeSprite.alpha = FlxEase.linear(Math.max(0, cooldown) / hitCooldown);
        
        if (canMove)
        {
            activeGamepad = FlxG.gamepads.lastActive;
            var gamepadAxis:Float = 0;
            if (activeGamepad != null)
                gamepadAxis = -activeGamepad.getXAxis(LEFT_ANALOG_STICK);
                
            var movingRight:Int = FlxG.keys.anyPressed([D]) ? 1 : 0;
            var movingLeft:Int = FlxG.keys.anyPressed([A]) ? 1 : 0;
            var dir:Float = (movingRight - movingLeft) - gamepadAxis;

            if (dir != 0)
                facingDirection = dir > 0 ? 1 : -1;

            if (wasDashPressed() && dashCooldown <= 0)
            {
                dashDirection = facingDirection;
                dashTimer = DASH_DURATION;
                dashCooldown = DASH_COOLDOWN;
                dashInvulnerabilityTimer = DASH_INVULNERABILITY_DURATION;
                dashInvencible = true;
                dashExplosionParticles.play(hitbox.x + hitbox.width * 0.5, hitbox.y + hitbox.height * 0.5);
                sessionDashes++;
            }

            if (dashTimer > 0)
            {
                hitbox.velocity.x = dashDirection * DASH_SPEED;
                dashTimer = Math.max(0, dashTimer - elapsed);
            }
            else
                hitbox.velocity.x = dir * playerSpeed;

            var visualDirection:Float = dashTimer > 0 ? dashDirection : dir;

            if (hitbox.isTouching(DOWN))
            {
                var angle:Float = Math.ffloor(playerSprite.angle % 360);
                playerSprite.angle = 90 * Math.round(angle / 90);
            }
            else if (visualDirection != 0)
                playerSprite.angle += visualDirection * 360 * elapsed;
            else
            {
                var targetAngle:Float = 90 * Math.round(playerSprite.angle / 90);
                var angleDifference:Float = targetAngle - playerSprite.angle;
                var rotationStep:Float = 360 * elapsed;

                if (Math.abs(angleDifference) <= rotationStep)
                    playerSprite.angle = targetAngle;
                else
                    playerSprite.angle += (angleDifference > 0 ? rotationStep : -rotationStep);
            }
        }
        
        // update graphic //
        if (health <= 0 && !isKilled)
        {
            if (onKill != null)
            {
                particleEmitter.start(true, 0, 24);
                playerFadeSprite.visible = false;
                playerSprite.visible = false;
                dialHealth.visible = false;
                dialFrame.visible = false;
                GlobalMixer.sfx.play("assets/sounds/sfx_death.ogg");
                sessionDeaths++;
                if (FlxG.save.data.stats.deaths != null)
                    FlxG.save.data.stats.deaths++;
                onKill();
            }
            isKilled = true;
        }
        
        playerFadeSprite.angle = playerSprite.angle;
        dialHealth.angle = playerSprite.angle;
        dialFrame.angle = playerSprite.angle;
    }

    public function setDashMode(mode:DashMode):Void
    {
        dashMode = mode;
        jumpTapTimer = 0;
    }

    function wasDashPressed():Bool
    {
        if (dashMode == DashMode.SHIFT)
            return FlxG.keys.justPressed.SHIFT || (activeGamepad != null && activeGamepad.justPressed.X);

        if (!FlxG.keys.anyJustPressed([UP, SPACE, Z, W]))
            return false;

        if (jumpTapTimer > 0)
        {
            jumpTapTimer = 0;
            return true;
        }

        jumpTapTimer = DOUBLE_TAP_WINDOW;
        return false;
    }
    
    public function reboot()
    {
        health = maxHealth;
        isKilled = false;
        dashTimer = 0;
        dashCooldown = 0;
        dashInvulnerabilityTimer = 0;
        dashInvencible = false;
        jumpTapTimer = 0;
        playerFadeSprite.visible = true;
        playerSprite.visible = true;
        dialHealth.visible = true;
        updateHealthDial();
    }
    
    public function damage()
    {
        if (dashInvencible)
            return;

        if (invencible && !wasHit)
        {
            trace("The player was hit! ");
            return;
        }
        
        if (wasHit || health <= 0)
            return;
            
        wasHit = true;
        cooldown = hitCooldown;
        health--;
        
        particleEmitter.setPosition(hitbox.x + hitbox.width * 0.5, hitbox.y + hitbox.height * 0.5);
        particleEmitter.start(true, 0, 12);
        
        GlobalMixer.sfx.play('assets/sounds/sfx_hit${FlxG.random.int(1, 3)}.ogg');
        
        sessionHits++;
        if (FlxG.save.data.stats.hits != null)
            FlxG.save.data.stats.hits++;
            
        FlxG.camera.shake(0.1, 0.25);
        
        updateHealthDial();
    }
    
    public function resetStats()
    {
        sessionDeaths = 0;
        sessionHits = 0;
        sessionDashes = 0;
    }
    
    // o único lugar que mexe no dial; chame de novo se a vida mudar por outro caminho (cura, restart)
    inline function updateHealthDial()
    {
        dialHealth.setDamage(maxHealth - health, maxHealth);
        dialHealth.applyFrameMask(playerFrame, dialFrame);
        dialFrame.visible = dialHealth.visible;
    }
}

// dial de dano: preenche conforme a vida cai
private class DamageDial extends FlxPieDial
{
    // 0 = invisível; 1..max-1 = fatia crescente; max = quadrado inteiro (o frame 0 da biblioteca é o cheio)
    public function setDamage(damage:Int, max:Int)
    {
        var d:Int = Std.int(FlxMath.bound(damage, 0, max));
        visible = d > 0;
        animation.frameIndex = (d >= max) ? 0 : d;
    }
    
    public function applyFrameMask(source:FlxSprite, output:FlxSprite)
    {
        final maskBitmap:BitmapData = frame.paint();
        final sourceBitmap:BitmapData = source.frame.paint();
        final result:BitmapData = new BitmapData(sourceBitmap.width, sourceBitmap.height, true, FlxColor.TRANSPARENT);
        result.copyPixels(sourceBitmap, sourceBitmap.rect, new Point(), maskBitmap, new Point(), true);
        maskBitmap.dispose();
        sourceBitmap.dispose();
        output.pixels = result;
    }
    
    // o construtor da biblioteca faz amount = 1.0, que mandava o frame para fora do intervalo e gerava o aviso
    override function set_amount(f:Float):Float
    {
        @:bypassAccessor amount = FlxMath.bound(f, 0, 1);
        return amount;
    }
}
