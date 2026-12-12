package h3ck.compat;

import backend.Song.SwagSong;
import haxe.Json;
import mikolka.funkin.custom.NativeFileSystem;
import states.editors.content.VSlice;

using StringTools;

/**
 * Loads charts made for other engines and hands them to the game as Psych (`psych_v1`) charts.
 *
 *  - V-Slice:  data/songs/<song>/<song>-chart.json + <song>-metadata.json
 *              (converted with P-Slice's own `VSlice.convertToPsych`)
 *  - Codename: songs/<song>/charts/<difficulty>.json + songs/<song>/meta.json
 *
 * Known limits of the Codename converter: BPM changes and gf strumlines are not converted yet,
 * and only 4 keys are supported.
 */
class ChartAdapter
{
	/**
	 * @param songKey chart name as Psych asks for it, e.g. `bopeebo-hard`
	 * @param folder  song folder, e.g. `bopeebo`
	 */
	public static function tryLoad(songKey:String, folder:String):Null<SwagSong>
	{
		var difficulty:String = difficultyOf(songKey, folder);
		try
		{
			var fromVSlice:Null<SwagSong> = loadVSlice(folder, difficulty);
			if (fromVSlice != null)
				return fromVSlice;
			return loadCodename(folder, difficulty);
		}
		catch (e:Dynamic)
		{
			trace('[H3CK] Could not convert chart "$songKey": $e');
			return null;
		}
	}

	static function difficultyOf(songKey:String, folder:String):String
	{
		if (!songKey.startsWith(folder))
			return 'normal';
		var rest:String = songKey.substr(folder.length);
		if (rest.length == 0)
			return 'normal';
		return rest.startsWith('-') ? rest.substr(1) : rest;
	}

	// ---------------------------------------------------------------- V-Slice

	static function loadVSlice(folder:String, difficulty:String):Null<SwagSong>
	{
		var chartPath:String = Paths.getPath('data/songs/$folder/$folder-chart.json', TEXT);
		var metaPath:String = Paths.getPath('data/songs/$folder/$folder-metadata.json', TEXT);
		if (!NativeFileSystem.exists(chartPath) || !NativeFileSystem.exists(metaPath))
			return null;

		var chart:VSliceChart = cast Json.parse(NativeFileSystem.getContent(chartPath));
		var metadata:VSliceMetadata = cast Json.parse(NativeFileSystem.getContent(metaPath));
		var converted:PsychPackage = VSlice.convertToPsych(chart, metadata);

		var song:Null<SwagSong> = converted.difficulties.get(difficulty);
		if (song == null)
			song = converted.difficulties.get(difficulty.toLowerCase());
		if (song == null)
			return null;

		// Psych keeps events in a separate file, so merge the converted ones into the chart
		if (converted.events != null && converted.events.events != null)
			song.events = song.events.concat(converted.events.events);
		return song;
	}

	// ---------------------------------------------------------------- Codename

	static function loadCodename(folder:String, difficulty:String):Null<SwagSong>
	{
		for (name in SongFolders.candidates(folder))
		{
			var chartPath:String = Paths.getPath('songs/$name/charts/$difficulty.json', TEXT);
			if (!NativeFileSystem.exists(chartPath))
				continue;

			var chart:Dynamic = Json.parse(NativeFileSystem.getContent(chartPath));
			var metaPath:String = Paths.getPath('songs/$name/meta.json', TEXT);
			var meta:Dynamic = NativeFileSystem.exists(metaPath) ? Json.parse(NativeFileSystem.getContent(metaPath)) : {};
			return fromCodename(chart, meta, folder);
		}
		return null;
	}

	public static function fromCodename(chart:Dynamic, meta:Dynamic, folder:String):SwagSong
	{
		var bpm:Float = meta.bpm != null ? meta.bpm : 100;
		var beatsPerSection:Float = meta.beatsPerMeasure != null ? meta.beatsPerMeasure : 4;
		var sectionMs:Float = beatsPerSection * 60000 / bpm;

		var lines:Array<Dynamic> = chart.strumLines != null ? chart.strumLines : [];
		var noteTypes:Array<String> = chart.noteTypes != null ? chart.noteTypes : [];

		// characters and which strumline belongs to whom (type 0 = opponent, 1 = player, 2 = girlfriend)
		var player1:String = 'bf';
		var player2:String = 'dad';
		var gfVersion:String = 'gf';
		var playerLine:Int = -1;
		var opponentLine:Int = -1;
		for (i in 0...lines.length)
		{
			var chars:Array<String> = lines[i].characters;
			var first:Null<String> = (chars != null && chars.length > 0) ? chars[0] : null;
			switch (Std.int(lines[i].type))
			{
				case 0:
					if (opponentLine < 0)
					{
						opponentLine = i;
						if (first != null) player2 = first;
					}
				case 1:
					if (playerLine < 0)
					{
						playerLine = i;
						if (first != null) player1 = first;
					}
				case 2:
					if (first != null) gfVersion = first;
			}
		}

		// events: "Camera Movement" decides mustHitSection, the rest go through as Psych events
		var camera:Array<{time:Float, line:Int}> = [];
		var events:Array<Dynamic> = [];
		var rawEvents:Array<Dynamic> = chart.events != null ? chart.events : [];
		for (e in rawEvents)
		{
			var params:Array<Dynamic> = e.params != null ? e.params : [];
			switch (Std.string(e.name))
			{
				case 'Camera Movement':
					camera.push({time: e.time, line: params.length > 0 ? Std.int(params[0]) : 0});
				case 'BPM Change':
					trace('[H3CK] BPM Change events are not converted yet (song "$folder")');
				default:
					events.push([e.time, [[e.name, param(params, 0), param(params, 1)]]]);
			}
		}
		camera.sort((a, b) -> a.time < b.time ? -1 : (a.time > b.time ? 1 : 0));

		// notes
		var parsed:Array<{time:Float, id:Int, length:Float, type:String, player:Bool}> = [];
		var lastTime:Float = 0;
		for (i in 0...lines.length)
		{
			var lineType:Int = Std.int(lines[i].type);
			if (lineType > 1)
				continue; // gf notes are skipped for now
			var notes:Array<Dynamic> = lines[i].notes != null ? lines[i].notes : [];
			for (n in notes)
			{
				var id:Int = Std.int(n.id);
				if (id < 0 || id > 3)
					continue;
				var typeIndex:Int = n.type != null ? Std.int(n.type) : 0;
				var typeName:String = (typeIndex > 0 && typeIndex <= noteTypes.length) ? noteTypes[typeIndex - 1] : '';
				var length:Float = n.sLen != null ? n.sLen : 0;
				parsed.push({time: n.time, id: id, length: length, type: typeName, player: lineType == 1});
				if (n.time + length > lastTime)
					lastTime = n.time + length;
			}
		}

		// sections
		var count:Int = Std.int(Math.max(1, Math.ceil((lastTime + 1) / sectionMs)));
		var sections:Array<Dynamic> = [];
		for (s in 0...count)
		{
			var start:Float = s * sectionMs;
			var focus:Int = 0; // Codename starts looking at the first strumline
			for (c in camera)
				if (c.time <= start + 1)
					focus = c.line;
			sections.push({
				sectionNotes: [],
				sectionBeats: beatsPerSection,
				mustHitSection: focus == playerLine,
				gfSection: false,
				altAnim: false
			});
		}

		for (n in parsed)
		{
			var index:Int = Std.int(Math.min(count - 1, Math.max(0, Math.floor(n.time / sectionMs))));
			var section:Dynamic = sections[index];
			var data:Int = (n.player == section.mustHitSection) ? n.id : n.id + 4;
			var entry:Array<Dynamic> = [n.time, data, n.length];
			if (n.type != '')
				entry.push(n.type);
			section.sectionNotes.push(entry);
		}

		var song:SwagSong = cast {
			song: meta.displayName != null ? meta.displayName : (meta.name != null ? meta.name : folder),
			notes: sections,
			events: events,
			bpm: bpm,
			needsVoices: meta.needsVoices != false,
			speed: chart.scrollSpeed != null ? chart.scrollSpeed : 2,
			offset: 0,
			player1: player1,
			player2: player2,
			gfVersion: gfVersion,
			stage: chart.stage != null ? chart.stage : 'stage',
			format: 'psych_v1'
		};
		return song;
	}

	static function param(params:Array<Dynamic>, index:Int):String
		return (index < params.length && params[index] != null) ? Std.string(params[index]) : '';
}
