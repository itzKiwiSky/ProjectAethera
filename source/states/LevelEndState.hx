package states;

import core.MusicSyncedState;
import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.graphics.frames.FlxAtlasFrames;
import flixel.FlxG;

// Project.xml: <window width="1280" height="720" />
class LevelEndState extends MusicSyncedState
{
    var decoFrame:FlxSprite;
    var decoSprite:FlxSprite;
    var lildeco:FlxSprite;
    var decoSeparator:FlxSprite;
    var pressEnter:FlxSprite;
    var resText:FlxText;
    var textLevelDisplay:FlxText;
    var textLevelArtist:FlxText;
    var statsDeaths:FlxText;
    var statsDashes:FlxText;
    var statsHitsText:FlxText;
    var statsAccuracy:FlxText;
    
    static inline final HYPERSPACE_BOLD:String = "assets/embed/fonts/hyperspace_bold.otf";
    static inline final HYPERSPACE:String = "assets/embed/fonts/hyperspace.otf";
    
    var hits:Int = 0;
    var deaths:Int = 0;
    var dashes:Int = 0;
    var accuracy:Float = 0;
    
    public function new(hits:Int, deaths:Int, dashes:Int)
    {
        super();
        this.hits = hits;
        this.deaths = deaths;
        this.dashes = dashes;
        this.accuracy = 100;
    }
    
    override public function create():Void
    {
        super.create();
        bgColor = 0xFF000000;
        
        decoFrame = new FlxSprite(-27, -16);
        decoFrame.loadGraphic("assets/images/menu/levelend/deco_frame.png");
        decoFrame.setPosition(-27, -16);
        
        decoSprite = new FlxSprite(61, 22);
        decoSprite.makeGraphic(1, 1, 0xFFFFFFFF);
        decoSprite.scale.set(20, 20);
        decoSprite.updateHitbox();
        decoSprite.angle = 45;
        decoSprite.setPosition(61, 22);
        
        resText = new FlxText();
        resText.font = HYPERSPACE_BOLD;
        resText.size = 32;
        resText.text = "level cleared";
        resText.fieldWidth = 600;
        resText.color = 0xFFFFFFFF;
        resText.updateHitbox();
        resText.setPosition(decoSprite.x + 37, decoSprite.y - 12);
        
        lildeco = new FlxSprite(897, 268);
        lildeco.frames = FlxAtlasFrames.fromSparrow("assets/images/menu/levelend/separators.png", "assets/images/menu/levelend/separators.xml");
        lildeco.animation.addByPrefix("lil_deco", "lil_deco", 12, true);
        lildeco.animation.addByPrefix("separator", "separator", 12, true);
        lildeco.animation.play("lil_deco");
        lildeco.scale.set(1, 1.4);
        lildeco.setPosition(FlxG.width * 0.5 - lildeco.width * 0.5 + 265, FlxG.height * 0.5 - lildeco.height * 0.5 + 12);
        
        decoSeparator = new FlxSprite(540, 169);
        decoSeparator.frames = FlxAtlasFrames.fromSparrow("assets/images/menu/levelend/separators.png", "assets/images/menu/levelend/separators.xml");
        decoSeparator.animation.addByPrefix("lil_deco", "lil_deco", 12, true);
        decoSeparator.animation.addByPrefix("separator", "separator", 12, true);
        decoSeparator.animation.play("separator");
        decoSeparator.setPosition(FlxG.width * 0.5 - decoSeparator.width * 0.5 + 211, FlxG.height * 0.5 - decoSeparator.height * 0.5 - 165);
        
        textLevelDisplay = new FlxText();
        textLevelDisplay.font = HYPERSPACE_BOLD;
        textLevelDisplay.size = 50;
        textLevelDisplay.text = "${level_name}";
        textLevelDisplay.fieldWidth = 600;
        textLevelDisplay.color = 0xFFFFFFFF;
        textLevelDisplay.updateHitbox();
        textLevelDisplay.setPosition(decoSeparator.x + 24, decoSeparator.y - 47);
        
        textLevelArtist = new FlxText();
        textLevelArtist.font = HYPERSPACE;
        textLevelArtist.size = 30;
        textLevelArtist.text = "${artist}";
        textLevelArtist.fieldWidth = 600;
        textLevelArtist.color = 0xFFFFFFFF;
        textLevelArtist.updateHitbox();
        textLevelArtist.setPosition(decoSeparator.x + 23, decoSeparator.y + 38);
        
        statsHitsText = new FlxText();
        statsHitsText.font = HYPERSPACE_BOLD;
        statsHitsText.size = 38;
        statsHitsText.text = "hits";
        statsHitsText.fieldWidth = 400;
        statsHitsText.color = 0xFFFFFFFF;
        statsHitsText.updateHitbox();
        statsHitsText.setPosition(decoSeparator.x + 48, decoSeparator.y + 112);
        
        statsDeaths = new FlxText();
        statsDeaths.font = HYPERSPACE_BOLD;
        statsDeaths.size = 38;
        statsDeaths.text = "deaths";
        statsDeaths.fieldWidth = 400;
        statsDeaths.color = 0xFFFFFFFF;
        statsDeaths.updateHitbox();
        statsDeaths.setPosition(statsHitsText.x, statsHitsText.y + 60);
        
        statsDashes = new FlxText();
        statsDashes.font = HYPERSPACE_BOLD;
        statsDashes.size = 38;
        statsDashes.text = "dashes";
        statsDashes.fieldWidth = 400;
        statsDashes.color = 0xFFFFFFFF;
        statsDashes.updateHitbox();
        statsDashes.setPosition(statsDeaths.x + 2, statsDeaths.y + 60);
        
        statsAccuracy = new FlxText();
        statsAccuracy.font = HYPERSPACE_BOLD;
        statsAccuracy.size = 38;
        statsAccuracy.text = "accuracy";
        statsAccuracy.fieldWidth = 400;
        statsAccuracy.color = 0xFFFFFFFF;
        statsAccuracy.updateHitbox();
        statsAccuracy.setPosition(statsDashes.x, statsDashes.y + 60);
        
        pressEnter = new FlxSprite(163, 528);
        pressEnter.loadGraphic("assets/images/menu/levelend/press_enter.png");
        pressEnter.scale.set(0.93, 0.93);
        pressEnter.setPosition(FlxG.width * 0.5 - pressEnter.width * 0.5, FlxG.height - pressEnter.height - 68);
        
        add(decoFrame);
        add(resText);
        add(decoSprite);
        add(lildeco);
        add(decoSeparator);
        add(textLevelDisplay);
        add(textLevelArtist);
        add(statsHitsText);
        add(statsDeaths);
        add(statsDashes);
        add(statsAccuracy);
        add(pressEnter);
    }
}
