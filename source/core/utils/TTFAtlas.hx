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

typedef TTFAtlasResult =
{
    font:FlxBitmapFont,
    cellW:Int,
    cellH:Int
}

/**
 * Simple class to generate `FlxBitmapFonts` 
 * Used on `Terminal` class
 */
class TTFAtlas
{
    // TextField 2px spacing
    static inline var GUTTER:Int = 2;
    
    static inline var PADDING:Int = 2;
    
    static inline var LETTERS:String = "\u0001"
        + "☺☻♥♦♣♠•◘○◙♂♀♪♫☼►◄↕‼¶§▬↨↑↓→←∟↔▲▼ !\"#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\\]^_`abcdefghijklmnopqrstuvwxyz{¦}~⌂ÇüéâäàåçêëèïîìÄÅÉæÆôöòûùÿÖÜ¢£¥₧ƒáíóúñÑªº¿⌐¬½¼¡«»░▒▓│┤╡╢╖╕╣║╗╝╜╛┐└┴┬├─┼╞╟╚╔╩╦╠═╬╧╨╤╥╙╘╒╓╫╪┘┌█▄▌▐▀αßΓπΣσµτΦΘΩδ∞φε∩≡±≥≤⌠⌡÷≈°∙·√ⁿ²■□";
        
    public static function build(fontPath:String, size:Int):TTFAtlasResult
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
        
        // File.saveBytes("output.png", atlas.encode(atlas.rect, new PNGEncoderOptions()));
        
        final graphic:FlxGraphic = FlxGraphic.fromBitmapData(atlas, false, 'ttf:$fontPath:$size');
        final font:FlxBitmapFont = FlxBitmapFont.fromMonospace(graphic, LETTERS, FlxPoint.get(cellW, cellH), null, FlxPoint.get(PADDING, PADDING));
        
        return {font: font, cellW: cellW, cellH: cellH};
    }
}
