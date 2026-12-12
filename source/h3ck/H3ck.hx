package h3ck;

import h3ck.compat.ModFormat;

/**
 * H3CK 3NG1NE
 *
 * Fork of P-Slice (Apache License 2.0). See THIRD_PARTY.md and NOTICE for the full credits.
 * This class is also exposed to HScript as `H3ck`.
 */
class H3ck
{
	public static inline var ENGINE_NAME:String = 'H3CK 3NG1NE';
	public static inline var ENGINE_VERSION:String = '0.1.0-dev';

	/** Detects which engine a mod folder was made for: psych, vslice, codename or unknown. */
	public static function formatOf(modFolder:String):String
		return ModFormat.detect(modFolder);
}
