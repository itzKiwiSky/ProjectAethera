package objects.menu.levelselect;

import states.substates.LevelSelectSubState.LevelSelectSubstate;
import flixel.util.FlxColor;
import flixel.FlxG;
import flixel.text.FlxText;
import flixel.FlxSprite;
import flixel.math.FlxMath;
import flixel.group.FlxSpriteGroup.FlxTypedSpriteGroup;

typedef CapeShake =
{
    var time:Float;
    var duration:Float;
    var intensity:Float;
    var baseAngle:Float;
}

inline final NEXA_FONT_BOLD_PATH:String = "assets/embed/fonts/nexa_bold.otf";
inline final NEXA_FONT_LIGHT_PATH:String = "assets/embed/fonts/nexa_light.otf";
inline final capeSize:Int = 190;

class MusicInfoSprite extends FlxTypedSpriteGroup<FlxSprite>
{
    var shakeCape:CapeShake = {
        time: 0,
        duration: 0,
        intensity: 0,
        baseAngle: 0,
    };
    
    var songList:Array<String> = [];
    
    var cape:FlxSprite;
    var capeBorder:FlxSprite;
    var songName:FlxText;
    var songAuthor:FlxText;
    
    public var currentlySelectedSong:Int = 0;
    
    public function new(sl:Array<String>)
    {
        super();
        
        y = FlxG.height;
        
        var pos:Float = 190;
        
        cape = new FlxSprite();
        songList = sl;
        cape.makeGraphic(capeSize, capeSize, FlxColor.WHITE);
        updateCape();
        cape.y = pos;
        add(cape);
        
        capeBorder = new FlxSprite();
        capeBorder.loadGraphic("assets/images/menu/levelselect/cape_border.png");
        capeBorder.setGraphicSize(capeSize, capeSize);
        capeBorder.updateHitbox();
        capeBorder.x = cape.x;
        capeBorder.y = pos;
        add(capeBorder);
        
        pos += cape.height + 32;
        
        songName = new FlxText();
        songName.font = NEXA_FONT_BOLD_PATH;
        songName.size = 24;
        songName.text = "${text_song_name}";
        songName.updateHitbox();
        songName.x = 64;
        songName.y = pos;
        songName.color = FlxColor.WHITE;
        add(songName);
        
        pos += songName.height + 24;
        
        songAuthor = new FlxText();
        songAuthor.font = NEXA_FONT_LIGHT_PATH;
        songAuthor.size = 16;
        songAuthor.text = "${text_author_music}";
        songAuthor.updateHitbox();
        songAuthor.x = 64;
        songAuthor.y = pos;
        songAuthor.color = FlxColor.WHITE;
        add(songAuthor);
        
        updateText();
    }
    
    public function updateCape()
    {
        @:privateAccess(LevelSelectSubstate) {
            if (LevelSelectSubstate.songList.length <= 0)
                return;
            final selectedIndex:Int = Std.int(FlxMath.bound(LevelSelectSubstate.currentlySelectedSong, 0, LevelSelectSubstate.songList.length - 1));
            cape.loadGraphic('assets/images/menu/levelselect/capes/${LevelSelectSubstate.songList[selectedIndex]}.png');
        }
        cape.setGraphicSize(capeSize, capeSize);
        
        cape.updateHitbox();
        cape.x = 64;
    }
    
    public function updateText()
    {
        @:privateAccess(LevelSelectSubstate) {
            if (LevelSelectSubstate.songTitles.length <= 0)
                return;
            final selectedIndex:Int = Std.int(FlxMath.bound(LevelSelectSubstate.currentlySelectedSong, 0, LevelSelectSubstate.songTitles.length - 1));
            songName.text = LevelSelectSubstate.songTitles[selectedIndex].meta.title;
            songName.updateHitbox();
            songAuthor.text = LevelSelectSubstate.songTitles[selectedIndex].meta.artist;
            songAuthor.updateHitbox();
        }
    }
    
    public function shakeAngle(duration:Float, intensity:Float)
    {
        shakeCape.duration = duration;
        shakeCape.time = duration;
        shakeCape.intensity = intensity;
    }
    
    public function updateShake(spr:FlxSprite, elapsed:Float)
    {
        if (shakeCape.time > 0)
        {
            shakeCape.time -= elapsed;
            var decay = Math.max(shakeCape.time / shakeCape.duration, 0); // 1 -> 0
            spr.angle = shakeCape.baseAngle + FlxG.random.float(-1, 1) * shakeCape.intensity * decay;
        }
        else
            spr.angle = shakeCape.baseAngle;
    }
    
    override function update(elapsed:Float)
    {
        super.update(elapsed);
        if (shakeCape.time > 0)
        {
            shakeCape.time -= elapsed;
            var decay = Math.max(shakeCape.time / shakeCape.duration, 0); // 1 -> 0
            cape.angle = shakeCape.baseAngle + FlxG.random.float(-1, 1) * shakeCape.intensity * decay;
        }
        else
            cape.angle = shakeCape.baseAngle;
            
        capeBorder.angle = cape.angle;
    }
    
    public function beatHit()
        shakeAngle(0.25, FlxG.random.float(4, 6));
}
