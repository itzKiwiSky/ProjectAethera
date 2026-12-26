package;

import core.Global.GlobalMixer;
import flixel.FlxSprite;
#if (windows)
import backend.FPSCounter;
#end
import openfl.display.StageScaleMode;
import openfl.Lib;
import states.BoostrapState;
#if EDITOR_ALLOWED
import states.EditorState;
#end
import flixel.FlxG;
import flixel.FlxGame;
import openfl.display.Sprite;

class Main extends Sprite
{
    var game:FlxGame;
    
    public static var screenWidth:Int = 1280;
    public static var screenHeight:Int = 720;
    
    #if (windows)
    public static var fpsVar:FPSCounter;
    #end
    
    var updateFrameRate:Int = 144;
    
    public function new()
    {
        super();
        game = new FlxGame(screenWidth, screenHeight, BoostrapState, updateFrameRate, updateFrameRate, true, false);
        
        addChild(game);
        
        FlxG.autoPause = false;
        FlxG.sound.volume = 1;
        FlxG.sound.muted = false;
        FlxG.sound.soundTrayEnabled = false;
        #if FLX_KEYBOARD
        FlxG.sound.volumeUpKeys = null;
        FlxG.sound.volumeDownKeys = null;
        FlxG.sound.muteKeys = null;
        #end
        
        GlobalMixer.init();
        
        FlxSprite.defaultAntialiasing = true;
        
        #if (windows)
        fpsVar = new FPSCounter(10, 3, 0xFFFFFF);
        addChild(fpsVar);
        #end
        
        Lib.current.stage.align = "tl";
        Lib.current.stage.scaleMode = StageScaleMode.NO_SCALE;
        
        FlxG.signals.gameResized.add((w:Int, h:Int) ->
        {
            if (FlxG.cameras != null)
                for (cam in FlxG.cameras.list)
                    if (cam != null && cam.filters != null)
                        resetSpriteCache(cam.flashSprite);
                        
            if (FlxG.game != null)
                resetSpriteCache(FlxG.game);
        });
    }
    
    static function resetSpriteCache(sprite:Sprite):Void
    {
        @:privateAccess {
            sprite.__cacheBitmap = null;
            sprite.__cacheBitmapData = null;
        }
    }
}
