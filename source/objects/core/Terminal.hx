package objects.core;

import flixel.FlxG;
import core.utils.TTFAtlas;
import openfl.display.PNGEncoderOptions;
import flixel.group.FlxSpriteGroup.FlxTypedSpriteGroup;
import flixel.FlxSprite;
import flixel.graphics.frames.FlxBitmapFont;
import flixel.input.keyboard.FlxKey;
import flixel.util.FlxColor;
import openfl.geom.ColorTransform;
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

enum abstract FrameStyle(String) to String
{
    var LINE = "┌┐└┘─│";
    var BOLD = "┏┓┗┛━┃";
    var ASCII = "++++-|";
    var DOUBLE = "╔╗╚╝═║";
    var BLOCK = "██████";
}

enum abstract FillStyle(String) to String
{
    var BLOCK = "█";
    var SEMIGRID = "▓";
    var HALFGRID = "▒";
    var GRID = "░";
    var EMPTY = " ";
}

typedef CursorState =
{
    var visible:Bool;
    var x:Int;
    var y:Int;
    var savedX:Int;
    var savedY:Int;
    var reversed:Bool;
    var cursorColor:FlxColor;
    var cursorBackColor:FlxColor;
}

typedef CellState =
{
    var color:FlxColor;
    var backColor:FlxColor;
    var dirty:Bool;
    var reversed:Bool;
}

enum TermOp
{
    Char(c:String);
    SetCursor(x:Int, y:Int);
    SetCursorVisible(v:Bool);
    ReverseCursor(v:Bool);
    SetCursorColor(c:FlxColor);
    SetCursorBackColor(c:FlxColor);
    Clear(x:Int, y:Int, w:Int, h:Int);
    Fill(style:FillStyle, x:Int, y:Int, w:Int, h:Int);
    Frame(style:FrameStyle, x:Int, y:Int, w:Int, h:Int);
}

class Terminal extends FlxTypedSpriteGroup<FlxSprite>
{
    var buffer:Array<Array<String>> = [];
    var bufferState:Array<Array<CellState>> = [];
    var stdin:Array<TermOp> = [];
    
    var font:FlxBitmapFont;
    
    public var terminalWidth:Int = 0;
    public var terminalHeight:Int = 0;
    
    var charWidth:Int = 32;
    var charHeight:Int = 32;
    
    var charCost:Float = 1;
    var accumulator:Float = 0;
    
    var numCols:Int = 0;
    var numRows:Int = 0;
    
    var needsRedraw:Bool = true;
    
    var cellRect:Rectangle = new Rectangle();
    var glyphMatrix:Matrix = new Matrix();
    var glyphTint:ColorTransform = new ColorTransform();
    
    var cursor:FlxSprite;
    var blinkTimer:Float = 0;
    
    public var blinkRate:Float = 0.5;
    public var cursorChar(default, set):String = "_";
    
    var currentCursor:CursorState = {
        visible: true,
        x: 0,
        y: 0,
        savedX: 0,
        savedY: 0,
        reversed: false,
        cursorColor: FlxColor.WHITE,
        cursorBackColor: FlxColor.BLACK,
    };
    
    public var speed:Int = 800;
    public var useInterrupt:Bool = false;
    public var interruptKey:FlxKey = FlxKey.ENTER;
    public var isInterrupted(default, set):Bool = false;
    public var autoRollUp:Bool = false;
    
    var canvas:FlxSprite;
    
    public function new(width:Int, height:Int, fontPath:String, fontSize:Int)
    {
        super();
        
        var atlas:TTFAtlasResult = TTFAtlas.build(fontPath, fontSize);
        
        this.charWidth = atlas.cellW;
        this.charHeight = atlas.cellH;
        
        this.terminalWidth = Std.int(width / charWidth);
        this.terminalHeight = Std.int(height / charHeight);
        
        this.font = atlas.font;
        numCols = this.terminalWidth;
        numRows = this.terminalHeight;
        
        for (y in 0...numRows)
        {
            var row:Array<String> = [];
            var stateRow:Array<CellState> = [];
            for (x in 0...numCols)
            {
                row.push(" ");
                stateRow.push({
                    color: currentCursor.cursorColor,
                    backColor: currentCursor.cursorBackColor,
                    dirty: true,
                    reversed: false,
                });
            }
            buffer.push(row);
            bufferState.push(stateRow);
        }
        
        canvas = new FlxSprite();
        canvas.makeGraphic(numCols * charWidth, numRows * charHeight, FlxColor.BLACK, true);
        canvas.updateHitbox();
        add(canvas);
        
        cursor = new FlxSprite();
        buildCursorGraphic();
        add(cursor);
    }
    
    function buildCursorGraphic():Void
    {
        cursor.makeGraphic(charWidth, charHeight, FlxColor.TRANSPARENT, true);
        
        var glyph = font.getCharFrame(cursorChar.charCodeAt(0));
        if (glyph == null)
            return;
            
        glyphMatrix.identity();
        glyphMatrix.translate(-glyph.frame.x, -glyph.frame.y);
        cellRect.setTo(0, 0, charWidth, charHeight);
        cursor.pixels.draw(font.parent.bitmap, glyphMatrix, null, null, cellRect);
        cursor.dirty = true;
    }
    
    function updateCursor(elapsed:Float):Void
    {
        blinkTimer += elapsed;
        
        var lit:Bool = (blinkTimer % (blinkRate * 2)) < blinkRate;
        cursor.visible = currentCursor.visible && lit;
        
        cursor.setPosition(canvas.x + currentCursor.x * charWidth, canvas.y + currentCursor.y * charHeight);
        cursor.color = currentCursor.cursorColor;
    }
    
    public function putChar(x:Int, y:Int, char:String):Void
    {
        if (x < 0 || y < 0 || x >= numCols || y >= numRows)
            return;
            
        buffer[y][x] = char;
        
        var state:CellState = bufferState[y][x];
        state.color = currentCursor.cursorColor;
        state.backColor = currentCursor.cursorBackColor;
        state.reversed = currentCursor.reversed;
        state.dirty = true;
        
        needsRedraw = true;
    }
    
    function drawCell(cx:Int, cy:Int):Void
    {
        var state:CellState = bufferState[cy][cx];
        
        var fg:FlxColor = state.reversed ? state.backColor : state.color;
        var bg:FlxColor = state.reversed ? state.color : state.backColor;
        
        var left:Int = cx * charWidth;
        var top:Int = cy * charHeight;
        cellRect.setTo(left, top, charWidth, charHeight);
        
        canvas.pixels.fillRect(cellRect, bg);
        
        var glyph = font.getCharFrame(buffer[cy][cx].charCodeAt(0));
        if (glyph != null)
        {
            glyphMatrix.identity();
            glyphMatrix.translate(left - glyph.frame.x, top - glyph.frame.y);
            
            glyphTint.redMultiplier = fg.redFloat;
            glyphTint.greenMultiplier = fg.greenFloat;
            glyphTint.blueMultiplier = fg.blueFloat;
            glyphTint.alphaMultiplier = fg.alphaFloat;
            
            canvas.pixels.draw(font.parent.bitmap, glyphMatrix, glyphTint, null, cellRect);
        }
        
        state.dirty = false;
    }
    
    function updateDirtyGlyphs():Void
    {
        canvas.pixels.lock();
        for (cy in 0...numRows)
        {
            for (cx in 0...numCols)
            {
                if (bufferState[cy][cx].dirty)
                    drawCell(cx, cy);
            }
        }
        canvas.pixels.unlock();
        
        canvas.dirty = true;
    }
    
    override function update(elapsed:Float)
    {
        super.update(elapsed);
        
        processStdin(elapsed);
        
        if (needsRedraw)
        {
            updateDirtyGlyphs();
            needsRedraw = false;
        }
        
        updateCursor(elapsed);
    }
    
    function processStdin(elapsed:Float)
    {
        if (needsRedraw)
        {
            updateDirtyGlyphs();
            needsRedraw = false;
        }
        
        if (useInterrupt && isInterrupted)
            return;
        if (stdin.length <= 0)
            return;
            
        var fb:Float = speed * elapsed + accumulator;
        var consumed:Int = 0;
        
        while (fb >= charCost && consumed < stdin.length)
        {
            var op:TermOp = stdin[consumed];
            consumed++;
            fb -= charCost;
            
            switch (op)
            {
                case Char("\x08"):
                    currentCursor.x = Std.int(Math.max(currentCursor.x - 1, 0));
                    
                case Char("\n"):
                    currentCursor.x = 0;
                    advanceLine();
                    
                case Char("\t"):
                    currentCursor.x += 4;
                    if (currentCursor.x >= numCols)
                    {
                        currentCursor.x = 0;
                        advanceLine();
                    }
                    
                case Char(c):
                    putChar(currentCursor.x, currentCursor.y, c);
                    currentCursor.x++;
                    if (currentCursor.x >= numCols)
                    {
                        currentCursor.x = 0;
                        advanceLine();
                    }
                    
                case SetCursor(x, y):
                    if (x >= 0 && y >= 0 && x < numCols && y < numRows)
                    {
                        currentCursor.x = x;
                        currentCursor.y = y;
                    }
                case SetCursorVisible(v):
                    currentCursor.visible = v;
                    
                case ReverseCursor(v):
                    currentCursor.reversed = v;
                    
                case SetCursorColor(c):
                    currentCursor.cursorColor = c;
                    
                case SetCursorBackColor(c):
                    currentCursor.cursorBackColor = c;
                    
                case Clear(x, y, w, h):
                    if (inBounds(x, y, w, h))
                        fillArea(" ", x, y, w, h);
                        
                case Fill(style, x, y, w, h):
                    if (inBounds(x, y, w, h))
                        fillArea(style, x, y, w, h);
                        
                case Frame(style, x, y, w, h):
                    if (inBounds(x, y, w, h))
                        frameArea(style, x, y, w, h);
            }
        }
        
        stdin.splice(0, consumed);
        accumulator = (stdin.length == 0) ? 0 : fb;
    }
    
    public function advanceLine():Void
    {
        currentCursor.y++;
        if (currentCursor.y >= numRows)
        {
            currentCursor.y = numRows - 1;
            rollup(1);
        }
    }
    
    function rollup(lines:Int):Void
    {
        if (!autoRollUp)
            return;
            
        final row:Int = buffer.length;
        final col:Int = buffer[0].length;
        final lines:Int = Math.round(Math.min(lines, row - 1));
        
        buffer.splice(0, lines);
        bufferState.splice(0, lines);
        
        for (r in row - lines...row)
        {
            buffer[r] = [];
            bufferState[r] = [];
            for (c in 0...col)
            {
                buffer[r][c] = " ";
                bufferState[r][c] = createCell(currentCursor.cursorColor, currentCursor.cursorBackColor, currentCursor.reversed, true);
            }
        }
        
        for (y in 0...buffer.length)
            for (x in 0...col)
                bufferState[y][x].dirty = true;
                
        needsRedraw = true;
    }
    
    inline function createCell(color:FlxColor, backColor:FlxColor, reversed:Bool = false, dirty:Bool = false):CellState
        return {
            color: color,
            backColor: backColor,
            reversed: reversed,
            dirty: dirty,
        };
        
    function set_isInterrupted(value:Bool):Bool
    {
        return isInterrupted = value;
    }
    
    function set_cursorChar(value:String):String
    {
        cursorChar = value;
        if (cursor != null)
            buildCursorGraphic();
        return value;
    }
    
    inline function inBounds(x:Int, y:Int, w:Int, h:Int):Bool
        return x >= 0 && y >= 0 && w > 0 && h > 0 && x + w <= numCols && y + h <= numRows;
        
    function fillArea(char:String, x:Int, y:Int, w:Int, h:Int):Void
    {
        for (cy in y...y + h)
            for (cx in x...x + w)
                putChar(cx, cy, char);
    }
    
    function frameArea(style:FrameStyle, x:Int, y:Int, w:Int, h:Int):Void
    {
        final s:String = style;
        final left:Int = x;
        final right:Int = x + w - 1;
        final top:Int = y;
        final bottom:Int = y + h - 1;
        
        putChar(left, top, s.charAt(0));
        putChar(right, top, s.charAt(1));
        putChar(left, bottom, s.charAt(2));
        putChar(right, bottom, s.charAt(3));
        
        for (cx in left + 1...right)
        {
            putChar(cx, top, s.charAt(4));
            putChar(cx, bottom, s.charAt(4));
        }
        
        for (cy in top + 1...bottom)
        {
            putChar(left, cy, s.charAt(5));
            putChar(right, cy, s.charAt(5));
        }
    }
    
    // ---------------------------------- PUBLIC ---------------------------------- //
    public function print(text:String, x:Int = -1, y:Int = -1):Void
    {
        if (x >= 0 && y >= 0)
            stdin.push(SetCursor(x, y));
            
        for (i in 0...text.length)
            stdin.push(Char(text.charAt(i)));
    }
    
    public function setCursorPos(x:Int, y:Int):Void
        stdin.push(SetCursor(x, y));
        
    public function setCursorVisible(v:Bool):Void
        stdin.push(SetCursorVisible(v));
        
    public function reverseCursor(v:Bool):Void
        stdin.push(ReverseCursor(v));
        
    public function setCursorColor(c:FlxColor):Void
        stdin.push(SetCursorColor(c));
        
    public function setCursorBackColor(c:FlxColor):Void
        stdin.push(SetCursorBackColor(c));
        
    public function clearRect(x:Int = 1, y:Int = 1, w:Int = 1, h:Int = 1):Void
        stdin.push(Clear(x, y, w, h));
        
    public function fillRect(style:FillStyle, x:Int, y:Int, w:Int, h:Int):Void
        stdin.push(Fill(style, x, y, w, h));
        
    public function drawBox(style:FrameStyle, x:Int, y:Int, w:Int, h:Int):Void
        stdin.push(Frame(style, x, y, w, h));
        
    public function blit(text:String, x:Int, y:Int):Void
    {
        for (line in text.split("\n"))
        {
            line = StringTools.replace(line, "\r", "");
            if (line.length == 0)
                continue;
                
            if (y >= numRows)
                break;
                
            print(line, x, y);
            y++;
        }
    }
    
    public function blitArray(text:Array<String>, x:Int, y:Int)
    {
        for (line in text)
        {
            if (line.length == 0)
                continue;
                
            if (y >= numRows)
                break;
                
            print(line, x, y);
            y++;
        }
    }
}
