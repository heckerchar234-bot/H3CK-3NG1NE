package h3ck.compat;

import mikolka.funkin.custom.NativeFileSystem;

/**
 * Codename keeps song audio in `songs/<song>/song/` (and its folders may contain spaces),
 * Psych in `songs/<song>/`. `song()` returns whichever key actually exists.
 */
class AudioPaths
{
	/** @param key e.g. `bopeebo/Inst` or `bopeebo/Voices-Player` */
	public static function song(key:String):String
	{
		var slash:Int = key.indexOf('/');
		if (slash == -1 || exists(key))
			return key;

		var file:String = key.substr(slash + 1);
		for (folder in SongFolders.candidates(key.substr(0, slash)))
		{
			var codename:String = '$folder/song/$file';
			if (exists(codename))
				return codename;
			var spaced:String = '$folder/$file';
			if (exists(spaced))
				return spaced;
		}
		return key;
	}

	static function exists(key:String):Bool
		return NativeFileSystem.exists(Paths.getPath(key + '.' + Paths.SOUND_EXT, SOUND, 'songs', true));
}
