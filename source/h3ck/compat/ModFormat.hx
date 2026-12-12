package h3ck.compat;

import mikolka.funkin.custom.NativeFileSystem;

using StringTools;

/**
 * Detects which engine a mod folder was made for by looking at its layout.
 * The result is a best guess based on typical files of each engine.
 */
class ModFormat
{
	public static inline var PSYCH:String = 'psych';
	public static inline var VSLICE:String = 'vslice';
	public static inline var CODENAME:String = 'codename';
	public static inline var UNKNOWN:String = 'unknown';

	/** @param modPath path of the mod folder, e.g. `mods/MyMod` */
	public static function detect(modPath:String):String
	{
		if (modPath == null || modPath.length == 0)
			return UNKNOWN;
		if (!modPath.endsWith('/'))
			modPath += '/';

		var psych:Int = 0;
		var vslice:Int = 0;
		var codename:Int = 0;

		// Psych Engine
		if (has(modPath + 'pack.json')) psych++;
		if (has(modPath + 'weeks')) psych++;
		if (hasExt(modPath + 'characters', '.json')) psych++;
		if (hasExt(modPath + 'stages', '.json')) psych++;

		// V-Slice (Polymod based)
		if (has(modPath + '_polymod_meta.json')) vslice += 2;
		if (has(modPath + 'data/levels')) vslice++;
		if (has(modPath + 'data/songs')) vslice++;
		if (hasExt(modPath + 'data/characters', '.json')) vslice++;

		// Codename Engine
		if (has(modPath + 'data/config')) codename++;
		if (has(modPath + 'data/weeks')) codename++;
		if (hasExt(modPath + 'data/characters', '.xml')) codename++;
		if (hasExt(modPath + 'data/stages', '.xml')) codename++;
		if (anySongHas(modPath + 'songs', 'charts')) codename++;

		var best:Int = Std.int(Math.max(psych, Math.max(vslice, codename)));
		if (best == 0)
			return UNKNOWN;

		var winners:Array<String> = [];
		if (psych == best) winners.push(PSYCH);
		if (vslice == best) winners.push(VSLICE);
		if (codename == best) winners.push(CODENAME);
		return winners.length == 1 ? winners[0] : UNKNOWN;
	}

	static function has(path:String):Bool
		return NativeFileSystem.exists(path);

	static function hasExt(dir:String, ext:String):Bool
	{
		if (!NativeFileSystem.exists(dir) || !NativeFileSystem.isDirectory(dir))
			return false;
		for (file in NativeFileSystem.readDirectory(dir))
			if (file.toLowerCase().endsWith(ext))
				return true;
		return false;
	}

	static function anySongHas(songsDir:String, sub:String):Bool
	{
		if (!NativeFileSystem.exists(songsDir) || !NativeFileSystem.isDirectory(songsDir))
			return false;
		var checked:Int = 0;
		for (song in NativeFileSystem.readDirectory(songsDir))
		{
			if (checked++ >= 50)
				break;
			if (NativeFileSystem.exists('$songsDir/$song/$sub'))
				return true;
		}
		return false;
	}
}
