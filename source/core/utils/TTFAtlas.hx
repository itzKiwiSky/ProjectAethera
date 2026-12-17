package core.utils;

import openfl.geom.Rectangle;
import openfl.text.Font;
import openfl.text.TextLineMetrics;
import flixel.graphics.FlxGraphic;
import flixel.graphics.frames.FlxBitmapFont;
import flixel.math.FlxPoint;
import openfl.Assets;
import openfl.display.BitmapData;
import openfl.geom.Matrix;
import openfl.text.TextField;
import openfl.text.TextFormat;
import flixel.FlxG;

typedef TTFAtlasResult =
{
    font:FlxBitmapFont,
    cellW:Int,
    cellH:Int
}

/**
 * Simple class to generate `FlxBitmapFont` 
 * Used on `Terminal` class
 */
class TTFAtlas
{
    // TextField 2px spacing
    static inline var GUTTER:Int = 2;
    
    static inline var PADDING:Int = 2;
    
    static inline var LETTERS:String = "\u0001"
        + "☺☻♥♦♣♠•◘○◙♂♀♪♫☼►◄↕‼¶§▬↨↑↓→←∟↔▲▼ !\"#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\\]^_`abcdefghijklmnopqrstuvwxyz{¦}~⌂ÇüéâäàåçêëèïîìÄÅÉæÆôöòûùÿÖÜ¢£¥₧ƒáíóúñÑªº¿⌐¬½¼¡«»░▒▓│┤╡╢╖╕╣║╗╝╜╛┐└┴┬├─┼╞╟╚╔╩╦╠═╬╧╨╤╥╙╘╒╓╫╪┘┌█▄▌▐▀αßΓπΣσµτΦΘΩδ∞φε∩≡±≥≤⌠⌡÷≈°∙·√ⁿ²■□";
        
    static final cache:Map<String, TTFAtlasResult> = new Map();
    
    public static function build(fontPath:String, size:Int):TTFAtlasResult
    {
        final key:String = 'ttf:$fontPath:$size';
        
        if (cache.exists(key))
            return cache.get(key);
            
        var atlas:BitmapData;
        var cellW:Int;
        var cellH:Int;
        
        if (FlxG.bitmap.checkCache(key))
        {
            final cached:FlxGraphic = FlxG.bitmap.get(key);
            final cachedSize = cacheSizes.get(key);
            
            if (cachedSize != null)
            {
                cellW = cachedSize.cellW;
                cellH = cachedSize.cellH;
            }
            else
            {
                final measured = measureFont(fontPath, size);
                cellW = measured.cellW;
                cellH = measured.cellH;
                cacheSizes.set(key, measured);
            }
            
            final font:FlxBitmapFont = FlxBitmapFont.fromMonospace(cached, LETTERS, FlxPoint.get(cellW, cellH), null, FlxPoint.get(PADDING, PADDING));
            
            final result:TTFAtlasResult = {font: font, cellW: cellW, cellH: cellH};
            cache.set(key, result);
            return result;
        }
        
        final generated = generateFontBitmap(fontPath, size);
        atlas = generated.atlas;
        cellW = generated.cellW;
        cellH = generated.cellH;
        
        cacheSizes.set(key, {cellW: cellW, cellH: cellH});
        
        final graphic:FlxGraphic = FlxGraphic.fromBitmapData(atlas, false, 'ttf:$fontPath:$size');
        final font:FlxBitmapFont = FlxBitmapFont.fromMonospace(graphic, LETTERS, FlxPoint.get(cellW, cellH), null, FlxPoint.get(PADDING, PADDING));
        
        final result:TTFAtlasResult = {font: font, cellW: cellW, cellH: cellH};
        cache.set(key, result);
        return result;
    }
    
    static final cacheSizes:Map<String, {cellW:Int, cellH:Int}> = new Map();
    
    static function measureFont(fontPath:String, size:Int):{cellW:Int, cellH:Int}
    {
        final ttf:Font = Assets.getFont(fontPath);
        
        var tf:TextField = new TextField();
        tf.embedFonts = true;
        tf.defaultTextFormat = new TextFormat(ttf.fontName, size, 0xFFFFFF);
        tf.text = "M";
        
        final m:TextLineMetrics = tf.getLineMetrics(0);
        return {
            cellW: Math.ceil(m.width),
            cellH: Math.ceil(m.ascent + m.descent)
        };
    }
    
    static function generateFontBitmap(fontPath:String, size:Int):{atlas:BitmapData, cellW:Int, cellH:Int}
    {
        final ttf:Font = Assets.getFont(fontPath);
        
        var tf:TextField = new TextField();
        tf.embedFonts = true;
        tf.defaultTextFormat = new TextFormat(ttf.fontName, size, 0xFFFFFF);
        tf.text = "M";
        
        // monospaced font
        final m:TextLineMetrics = tf.getLineMetrics(0);
        final cellW:Int = Math.ceil(m.width);
        final cellH:Int = Math.ceil(m.ascent + m.descent);
        
        // passo entre uma célula e a próxima (célula + padding)
        final stepX:Int = cellW + PADDING;
        final stepY:Int = cellH + PADDING;
        
        final atlas:BitmapData = new BitmapData(stepX * 16, stepY * 16, true, 0x00000000);
        final matrix:Matrix = new Matrix();
        final clip:Rectangle = new Rectangle();
        
        for (i in 0...LETTERS.length)
        {
            if (i == 0)
                continue; // pos 0 is a fake glyph(\u0001)
                
            tf.text = LETTERS.charAt(i);
            
            final cellX:Int = (i % 16) * stepX;
            final cellY:Int = Std.int(i / 16) * stepY;
            
            matrix.identity();
            matrix.translate(cellX - GUTTER, cellY - GUTTER);
            
            // só pinta dentro da própria célula, nada vaza pros vizinhos
            clip.setTo(cellX, cellY, cellW, cellH);
            atlas.draw(tf, matrix, null, null, clip);
        }
        
        return {atlas: atlas, cellW: cellW, cellH: cellH};
    }
}
