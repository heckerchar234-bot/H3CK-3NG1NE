package h3ck.compat;

import haxe.Json;
import haxe.xml.Access;
import mikolka.funkin.custom.NativeFileSystem;

using StringTools;

/**
 * Converts characters made for other engines into the Psych-style JSON that
 * `objects.Character.loadCharacterFile` already understands.
 *
 *  - V-Slice:  data/characters/<name>.json
 *  - Codename: data/characters/<name>.xml
 *
 * Positions of converted characters may need small manual tuning, because every engine
 * places sprites a little differently.
 */
class CharacterAdapter
{
	static final DEFAULT_COLOR:Array<Int> = [161, 161, 161];

	/** Returns a Psych-style character file (as Dynamic), or null when no foreign character was found. */
	public static function tryLoad(name:String):Dynamic
	{
		var jsonPath:String = Paths.getPath('data/characters/$name.json', TEXT);
		if (NativeFileSystem.exists(jsonPath))
		{
			try
			{
				return fromVSlice(name, Json.parse(NativeFileSystem.getContent(jsonPath)));
			}
			catch (e:Dynamic)
			{
				trace('[H3CK] Could not convert V-Slice character "$name": $e');
			}
		}

		var xmlPath:String = Paths.getPath('data/characters/$name.xml', TEXT);
		if (NativeFileSystem.exists(xmlPath))
		{
			try
			{
				return fromCodename(name, NativeFileSystem.getContent(xmlPath));
			}
			catch (e:Dynamic)
			{
				trace('[H3CK] Could not convert Codename character "$name": $e');
			}
		}
		return null;
	}

	public static function fromVSlice(name:String, data:Dynamic):Dynamic
	{
		var offsets:Array<Float> = pair(data.offsets);
		var camOffsets:Array<Float> = pair(data.cameraOffsets);
		var mainImage:String = stripLibrary(data.assetPath);
		var images:Array<String> = [];
		if (mainImage != null)
			images.push(mainImage);

		var anims:Array<Dynamic> = [];
		var list:Array<Dynamic> = data.animations != null ? data.animations : [];
		for (a in list)
		{
			var animImage:String = stripLibrary(a.assetPath);
			if (animImage != null && !images.contains(animImage))
				images.push(animImage);

			var animOffsets:Array<Float> = pair(a.offsets);
			var indices:Array<Int> = [];
			if (a.frameIndices != null)
				for (i in (a.frameIndices : Array<Dynamic>))
					indices.push(Std.int(i));

			anims.push({
				anim: a.name,
				name: a.prefix,
				fps: a.frameRate != null ? Std.int(a.frameRate) : 24,
				loop: a.looped == true,
				indices: indices,
				offsets: [Std.int(animOffsets[0]), Std.int(animOffsets[1])]
			});
		}

		var icon:String = name;
		if (data.healthIcon != null && data.healthIcon.id != null)
			icon = data.healthIcon.id;

		return {
			animations: anims,
			image: data.renderType == 'multisparrow' ? images.join(',') : mainImage,
			scale: data.scale != null ? data.scale : 1,
			sing_duration: data.singTime != null ? data.singTime : 4,
			healthicon: icon,
			position: [offsets[0], offsets[1]],
			camera_position: [camOffsets[0], camOffsets[1]],
			flip_x: data.flipX == true,
			no_antialiasing: data.isPixel == true,
			healthbar_colors: DEFAULT_COLOR.copy(),
			vocals_file: ''
		};
	}

	public static function fromCodename(name:String, text:String):Dynamic
	{
		var root:Xml = Xml.parse(text).firstElement();
		if (root == null)
			return null;

		var c:Access = new Access(root);
		var defaultFps:Int = Std.int(num(attr(root, 'defFps'), 24));

		var anims:Array<Dynamic> = [];
		for (a in c.nodes.anim)
		{
			var animName:String = a.x.get('name');
			var prefix:String = a.x.exists('anim') ? a.x.get('anim') : animName;
			anims.push({
				anim: animName,
				name: prefix,
				fps: Std.int(num(attr(a.x, 'fps'), defaultFps)),
				loop: attr(a.x, 'loop') == 'true',
				indices: parseRange(attr(a.x, 'indices')),
				offsets: [Std.int(num(attr(a.x, 'x'), 0)), Std.int(num(attr(a.x, 'y'), 0))]
			});
		}

		var sprite:String = attr(root, 'sprite');
		if (sprite == null)
			sprite = name;
		var icon:String = attr(root, 'icon');

		return {
			animations: anims,
			image: 'characters/' + sprite,
			scale: num(attr(root, 'scale'), 1),
			sing_duration: num(attr(root, 'holdTime'), 4),
			healthicon: icon != null ? icon : name,
			position: [num(attr(root, 'x'), 0), num(attr(root, 'y'), 0)],
			camera_position: [num(attr(root, 'camx'), 0), num(attr(root, 'camy'), 0)],
			flip_x: attr(root, 'flipX') == 'true',
			no_antialiasing: attr(root, 'antialiasing') == 'false',
			healthbar_colors: parseColor(attr(root, 'color')),
			vocals_file: ''
		};
	}

	// ---------------------------------------------------------------- helpers

	/** V-Slice asset paths can carry a library prefix, like `shared:characters/bf`. */
	static function stripLibrary(path:Null<String>):Null<String>
	{
		if (path == null)
			return null;
		var colon:Int = path.indexOf(':');
		return colon == -1 ? path : path.substr(colon + 1);
	}

	static function attr(node:Xml, field:String):Null<String>
		return node.exists(field) ? node.get(field) : null;

	static function num(s:Null<String>, fallback:Float):Float
	{
		if (s == null)
			return fallback;
		var f:Float = Std.parseFloat(s);
		return Math.isNaN(f) ? fallback : f;
	}

	/** Reads a `[x, y]` array from JSON data, defaulting to `[0, 0]`. */
	static function pair(value:Dynamic):Array<Float>
	{
		var out:Array<Float> = [0, 0];
		if (value != null)
		{
			var arr:Array<Dynamic> = value;
			if (arr.length > 0) out[0] = arr[0];
			if (arr.length > 1) out[1] = arr[1];
		}
		return out;
	}

	/** Codename style ranges: `0..3,5,8..6` (both ends included). */
	static function parseRange(input:Null<String>):Array<Int>
	{
		var out:Array<Int> = [];
		if (input == null)
			return out;

		for (raw in input.split(','))
		{
			var part:String = raw.trim();
			if (part.length == 0)
				continue;

			var dots:Int = part.indexOf('..');
			if (dots == -1)
			{
				var single:Null<Int> = Std.parseInt(part);
				if (single != null)
					out.push(single);
				continue;
			}

			var from:Null<Int> = Std.parseInt(part.substring(0, dots).trim());
			var to:Null<Int> = Std.parseInt(part.substring(dots + 2).trim());
			if (from == null || to == null)
				continue;

			if (from <= to)
				for (i in from...to + 1)
					out.push(i);
			else
			{
				var i:Int = from;
				while (i >= to)
					out.push(i--);
			}
		}
		return out;
	}

	static function parseColor(input:Null<String>):Array<Int>
	{
		if (input == null)
			return DEFAULT_COLOR.copy();

		var hex:String = input.trim();
		if (hex.startsWith('#'))
			hex = hex.substr(1);
		else if (hex.startsWith('0x') || hex.startsWith('0X'))
			hex = hex.substr(2);
		if (hex.length == 8) // AARRGGBB
			hex = hex.substr(2);
		if (hex.length != 6)
			return DEFAULT_COLOR.copy();

		var value:Null<Int> = Std.parseInt('0x' + hex);
		if (value == null)
			return DEFAULT_COLOR.copy();
		return [(value >> 16) & 0xFF, (value >> 8) & 0xFF, value & 0xFF];
	}
}
