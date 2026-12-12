package h3ck.compat;

using StringTools;

/**
 * Psych turns song names into `dashed-names`, but Codename song folders often keep spaces
 * (e.g. `winter horrorland`). This lists the folder names worth trying for a given song.
 */
class SongFolders
{
	public static function candidates(folder:String):Array<String>
	{
		var out:Array<String> = [folder];
		var spaced:String = folder.replace('-', ' ');
		if (spaced != folder)
			out.push(spaced);
		return out;
	}
}
