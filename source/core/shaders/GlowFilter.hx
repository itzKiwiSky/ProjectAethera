package core.shaders;

import openfl.display.BitmapData;
import openfl.display.DisplayObjectRenderer;
import openfl.display.Shader;
import openfl.filters.BitmapFilter;
import openfl.filters.BitmapFilterShader;

@:access(openfl.filters.BitmapFilter)
class GlowFilter extends BitmapFilter
{
    static inline var GLOW_THRESHOLD:Float = 0.7;

    final thresholdShader:GlowThresholdShader;
    final horizontalBlurShader:GlowBlurShader;
    final verticalBlurShader:GlowBlurShader;
    final compositeShader:GlowCompositeShader;

    final power:Float;
    final strength:Float;
    final contrast:Float;
    var color:Int;

    public function new(power:Float = 0.002, strength:Float = 0.0, contrast:Float = 0.0, color:Int = 0xFFFFFFFF)
    {
        super();

        this.power = power;
        this.strength = strength;
        this.contrast = contrast;
        this.color = color;

        thresholdShader = new GlowThresholdShader();
        horizontalBlurShader = new GlowBlurShader();
        verticalBlurShader = new GlowBlurShader();
        compositeShader = new GlowCompositeShader();

        thresholdShader.data.uThreshold.value = [GLOW_THRESHOLD];
        thresholdShader.data.uContrast.value = [contrast];

        horizontalBlurShader.data.uGlowPower.value = [power];
        horizontalBlurShader.data.uDirection.value = [1.0, 0.0];
        verticalBlurShader.data.uGlowPower.value = [power];
        verticalBlurShader.data.uDirection.value = [0.0, 1.0];

        compositeShader.data.uGlowStrength.value = [strength + 0.5];
        setColor(color);

        __numShaderPasses = 4;
        __preserveObject = true;
    }

    public function setColor(color:Int):Void
    {
        this.color = color;
        compositeShader.data.uGlowColor.value = [
            ((color >> 16) & 0xFF) / 255.0,
            ((color >> 8) & 0xFF) / 255.0,
            (color & 0xFF) / 255.0
        ];
    }

    public override function clone():BitmapFilter
    {
        return new GlowFilter(power, strength, contrast, color);
    }

    @:noCompletion private override function __initShader(renderer:DisplayObjectRenderer, pass:Int, sourceBitmapData:BitmapData):Shader
    {
        return switch (pass)
        {
            case 0: thresholdShader;
            case 1: horizontalBlurShader;
            case 2: verticalBlurShader;
            case 3:
                compositeShader.sourceBitmap.input = sourceBitmapData;
                compositeShader;
            default: throw 'Invalid glow filter pass: $pass';
        };
    }
}

private class GlowThresholdShader extends BitmapFilterShader
{
    @:glFragmentSource("
        uniform sampler2D openfl_Texture;
        uniform float uThreshold;
        uniform float uContrast;
        varying vec2 openfl_TextureCoordv;

        void main(void)
        {
            vec4 color = texture2D(openfl_Texture, openfl_TextureCoordv);
            vec3 contrasted = color.rgb * (1.0 + uContrast);
            float luminance = dot(contrasted, vec3(0.299, 0.587, 0.114));
            float contribution = smoothstep(uThreshold, min(1.0, uThreshold + 0.25), luminance);
            gl_FragColor = vec4(contrasted * contribution, color.a * contribution);
        }
    ")
    public function new()
    {
        super();
    }
}

private class GlowBlurShader extends BitmapFilterShader
{
    @:glFragmentSource("
        uniform sampler2D openfl_Texture;
        uniform vec2 openfl_TextureSize;
        uniform float uGlowPower;
        uniform vec2 uDirection;
        varying vec2 openfl_TextureCoordv;

        void main(void)
        {
            vec2 texelStep = uGlowPower * max(openfl_TextureSize.x, openfl_TextureSize.y) / openfl_TextureSize;
            vec2 offset = texelStep * uDirection;
            vec4 color = texture2D(openfl_Texture, openfl_TextureCoordv) * 0.227027;
            color += texture2D(openfl_Texture, openfl_TextureCoordv + offset * 1.384615) * 0.316216;
            color += texture2D(openfl_Texture, openfl_TextureCoordv - offset * 1.384615) * 0.316216;
            color += texture2D(openfl_Texture, openfl_TextureCoordv + offset * 3.230769) * 0.070270;
            color += texture2D(openfl_Texture, openfl_TextureCoordv - offset * 3.230769) * 0.070270;
            gl_FragColor = color;
        }
    ")
    public function new()
    {
        super();
    }
}

private class GlowCompositeShader extends BitmapFilterShader
{
    @:glFragmentSource("
        uniform sampler2D openfl_Texture;
        uniform sampler2D sourceBitmap;
        uniform float uGlowStrength;
        uniform vec3 uGlowColor;
        varying vec2 openfl_TextureCoordv;

        void main(void)
        {
            vec4 original = texture2D(sourceBitmap, openfl_TextureCoordv);
            vec3 glow = texture2D(openfl_Texture, openfl_TextureCoordv).rgb;
            gl_FragColor = vec4(original.rgb + glow * uGlowColor * uGlowStrength, original.a);
        }
    ")
    public function new()
    {
        super();
    }
}
