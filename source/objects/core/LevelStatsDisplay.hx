package objects.core;

import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.FlxG;
import flixel.util.FlxColor;
import flixel.text.FlxText;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup.FlxTypedSpriteGroup;

class LevelStatsDisplay extends FlxTypedSpriteGroup<FlxSprite>
{
    var title:FlxText;
    
    var items:Array<String> = ["hits", "deaths", "rank"];
    
    public static var rank:Int = 0;
    public static var hits:Int = 0;
    public static var deaths:Int = 0;
    public static var onEnd:Null<Void->Void>;
    
    final startX:Float = FlxG.width * 0.5;
    
    var currentIdx:Int = 0;
    
    var texts:Array<FlxText> = [];
    var statsTexts:Array<FlxText> = [];
    
    var canPressEnter:Bool = false;
    
    public function new()
    {
        super();
        
        title = new FlxText();
        title.font = "assets/embed/fonts/hyperspace_bold.otf";
        title.size = 45;
        title.text = "level cleared".toUpperCase();
        title.scale.x = 1.2;
        title.updateHitbox();
        title.screenCenter(X);
        title.y = 176;
        add(title);
        
        var sprLine:FlxSprite = new FlxSprite();
        sprLine.makeGraphic(1, 1, FlxColor.WHITE);
        sprLine.setGraphicSize(title.width, 2);
        sprLine.updateHitbox();
        sprLine.screenCenter(X);
        sprLine.y = 240;
        add(sprLine);
        
        var sprHoriLine:FlxSprite = new FlxSprite();
        sprHoriLine.makeGraphic(1, 1, FlxColor.WHITE);
        sprHoriLine.setGraphicSize(2, 320);
        sprHoriLine.updateHitbox();
        sprHoriLine.screenCenter(X);
        sprHoriLine.y = 240;
        add(sprHoriLine);
        
        final startY:Float = 290;
        var lastHeight:Int = 0;
        final fontSize:Int = 37;
        
        for (i in 0...3)
        {
            var text:FlxText = new FlxText();
            text.font = "assets/embed/fonts/hyperspace.otf";
            text.size = fontSize;
            text.text = items[i];
            text.updateHitbox();
            text.x = startX - 300;
            text.y = startY + (text.height + fontSize) * i;
            lastHeight = Std.int(text.height + fontSize);
            text.alpha = 0;
            texts.push(text);
            add(text);
            
            var statText:FlxText = new FlxText();
            statText.font = "assets/embed/fonts/hyperspace.otf";
            statText.size = fontSize;
            statText.text = "x";
            statText.updateHitbox();
            statText.x = startX + 20;
            statText.y = startY + (statText.height + fontSize) * i;
            lastHeight = Std.int(statText.height + fontSize);
            statText.alpha = 0;
            
            statsTexts.push(statText);
            add(statText);
        }
        
        // updateItem();
    }
    
    public inline function play()
        updateItem();
        
    override function update(elapsed:Float)
    {
        super.update(elapsed);
        
        if (!canPressEnter)
            return;
            
        if (FlxG.keys.justPressed.ENTER)
        {
            canPressEnter = false;
            if (currentIdx < items.length - 1)
            {
                currentIdx++;
                updateItem();
            }
            else
            {
                currentIdx = items.length;
                if (onEnd != null)
                    onEnd();
            }
        }
    }
    
    function updateItem()
    {
        if (currentIdx < 0 || currentIdx >= items.length)
        {
            canPressEnter = false;
            return;
        }
        
        switch (currentIdx)
        {
            case 0:
                FlxTween.tween(texts[currentIdx], {alpha: 1, x: startX - 200}, 0.5, {
                    ease: FlxEase.backOut,
                    onComplete: (_) ->
                    {
                        FlxTween.num(0, 1, 0.25, {
                            onComplete: (_) ->
                            {
                                FlxTween.num(0, hits, 1, {
                                    onComplete: (_) -> canPressEnter = true
                                }, (n:Float) ->
                                    {
                                        statsTexts[currentIdx].text = Std.string(Std.int(n));
                                    });
                            }
                        }, (n:Float) -> statsTexts[currentIdx].alpha = n);
                    }
                });
                
            case 1:
                FlxTween.tween(texts[currentIdx], {alpha: 1, x: startX - 200}, 0.5, {
                    ease: FlxEase.backOut,
                    onComplete: (_) ->
                    {
                        FlxTween.num(0, 1, 0.25, {
                            onComplete: (_) ->
                            {
                                FlxTween.num(0, deaths, 1, {
                                    onComplete: (_) -> canPressEnter = true
                                }, (n:Float) ->
                                    {
                                        statsTexts[currentIdx].text = Std.string(Std.int(n)) + "x";
                                    });
                            }
                        }, (n:Float) -> statsTexts[currentIdx].alpha = n);
                    }
                });
                
            case 2:
                FlxTween.tween(texts[currentIdx], {alpha: 1, x: startX - 200}, 0.5, {
                    ease: FlxEase.backOut,
                    onComplete: (_) ->
                    {
                        FlxTween.num(0, 1, 0.25, {
                            onComplete: (_) ->
                            {
                                FlxTween.num(0, rank, 1, {
                                    onComplete: (_) ->
                                    {
                                        canPressEnter = true;
                                    }
                                }, (n:Float) ->
                                    {
                                        statsTexts[currentIdx].text = Std.string(Std.int(n)) + "x";
                                    });
                            }
                        }, (n:Float) -> statsTexts[currentIdx].alpha = n);
                    }
                });
        }
    }
}
