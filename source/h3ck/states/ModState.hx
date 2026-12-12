package h3ck.states;

import backend.Mods;
import flixel.text.FlxText;
import psychlua.HScript;

/**
 * A state that is written entirely as a script inside a mod (Codename style custom states).
 *
 * The script is looked up as `data/states/<name>.hx` (or `states/<name>.hx`) in the loaded mods.
 * Supported callbacks: create, postCreate, update, postUpdate, stepHit, beatHit, sectionHit, destroy.
 * Inside the script, `state` (also `game`) is this state, so `add`, `remove`, `insert` and every
 * other public field of the state can be used directly.
 *
 * Open one from a script or from code with `ModState.open('MyState')`.
 */
class ModState extends MusicBeatState
{
	public var stateName(default, null):String;
	public var stateData(default, null):Dynamic;
	public var scripts:Array<HScript> = [];

	// remembered so `FlxG.resetState()` can rebuild the same state
	static var lastName:String = null;
	static var lastData:Dynamic = null;

	public static function open(name:String, ?data:Dynamic):Void
		MusicBeatState.switchState(new ModState(name, data));

	public function new(?name:String, ?data:Dynamic)
	{
		super();
		if (name != null)
		{
			lastName = name;
			lastData = data;
		}
		stateName = lastName;
		stateData = lastData;
	}

	override function create():Void
	{
		loadScripts();
		super.create();

		if (scripts.length == 0)
		{
			var msg:FlxText = new FlxText(40, 40, FlxG.width - 80, 'State "$stateName" was not found.\nExpected data/states/$stateName.hx inside a mod.\n\nPress BACK to return.', 24);
			msg.scrollFactor.set();
			add(msg);
		}

		callScripts('create');
		callScripts('postCreate');
	}

	override function update(elapsed:Float):Void
	{
		callScripts('update', [elapsed]);
		super.update(elapsed);
		callScripts('postUpdate', [elapsed]);

		if (scripts.length == 0 && controls.BACK)
			MusicBeatState.switchState(new MainMenuState());
	}

	override function stepHit():Void
	{
		super.stepHit();
		callScripts('stepHit', [curStep]);
	}

	override function beatHit():Void
	{
		super.beatHit();
		callScripts('beatHit', [curBeat]);
	}

	override function sectionHit():Void
	{
		super.sectionHit();
		callScripts('sectionHit', [curSection]);
	}

	override function destroy():Void
	{
		callScripts('destroy');
		for (hs in scripts)
			hs.destroy();
		scripts = [];
		super.destroy();
	}

	public function callScripts(func:String, ?args:Array<Dynamic>):Void
	{
		for (hs in scripts)
		{
			if (hs == null || !hs.exists(func))
				continue;
			try
			{
				hs.call(func, args);
			}
			catch (e:Dynamic)
			{
				trace('[H3CK] Error in state "$stateName" -> $func: $e');
			}
		}
	}

	function loadScripts():Void
	{
		var found:Array<String> = [];
		#if MODS_ALLOWED
		for (relative in ['data/states/$stateName.hx', 'states/$stateName.hx'])
			for (path in Mods.directoriesWithFile(Paths.getSharedPath(), relative))
				if (!found.contains(path))
					found.push(path);
		#end

		for (path in found)
		{
			try
			{
				var hs:HScript = new HScript(null, path, null, true);
				hs.set('state', this);
				hs.set('game', this);
				hs.set('stateName', stateName);
				hs.set('stateData', stateData);
				hs.set('ModState', ModState);
				hs.set('MusicBeatState', MusicBeatState);
				hs.execute();
				scripts.push(hs);
			}
			catch (e:Dynamic)
			{
				trace('[H3CK] Could not load state script "$path": $e');
			}
		}
	}
}
