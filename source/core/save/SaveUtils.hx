package core.save;

import flixel.FlxG;

class SaveUtils
{
    public static function bind(path:String, ?schema:Class<Dynamic>):Void
    {
        if (!FlxG.save.bind(path))
            throw new haxe.Exception('Failed to bind save "$path": ${FlxG.save.status}');

        if (schema != null)
            applyDefaults(schema);
    }

    public static function applyDefaults(schema:Class<Dynamic>):Void
    {
        if (!FlxG.save.isBound)
            throw new haxe.Exception("Cannot apply save schema before binding a save");

        var data:Dynamic = FlxG.save.data;
        var changed = false;

        for (field in Type.getClassFields(schema))
        {
            var defaultValue = Reflect.field(schema, field);
            var savedValue:Dynamic = Reflect.field(data, field);

            if (savedValue == null)
            {
                savedValue = defaultValue;
                Reflect.setField(data, field, savedValue);
                changed = true;
            }
            else
            {
                if (isAnonymousObject(defaultValue) && isAnonymousObject(savedValue))
                    changed = applyObjectDefaults(savedValue, defaultValue) || changed;
            }

            Reflect.setField(schema, field, savedValue);
        }

        if (changed && !FlxG.save.flush())
            throw new haxe.Exception("Failed to flush save after applying schema defaults");
    }

    static function applyObjectDefaults(data:Dynamic, defaults:Dynamic):Bool
    {
        var changed = false;

        for (field in Reflect.fields(defaults))
        {
            var defaultValue = Reflect.field(defaults, field);
            var savedValue:Dynamic = Reflect.field(data, field);

            if (savedValue == null)
            {
                Reflect.setField(data, field, defaultValue);
                changed = true;
            }
            else if (isAnonymousObject(defaultValue) && isAnonymousObject(savedValue))
            {
                changed = applyObjectDefaults(savedValue, defaultValue) || changed;
            }
        }

        return changed;
    }

    static function isAnonymousObject(value:Dynamic):Bool
    {
        return value != null && Type.getClass(value) == null && !Std.isOfType(value, Array);
    }
}
