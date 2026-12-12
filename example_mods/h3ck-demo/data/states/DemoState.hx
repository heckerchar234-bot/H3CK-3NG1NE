// H3CK 3NG1NE demo: a custom state written as a script.
// Open it from any HScript with:  ModState.open('DemoState');
// This file goes in a mod at  mods/<your mod>/data/states/DemoState.hx

var title:FlxText;
var hint:FlxText;
var time:Float = 0;

function create()
{
	var bg = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, 0xFF101018);
	bg.scrollFactor.set();
	add(bg);

	title = new FlxText(0, 120, FlxG.width, 'H3CK 3NG1NE', 64);
	title.alignment = 'center';
	add(title);

	hint = new FlxText(0, 260, FlxG.width, 'Custom state loaded from a mod script\nPress BACK to leave', 28);
	hint.alignment = 'center';
	add(hint);
}

function update(elapsed:Float)
{
	time += elapsed;
	title.y = 120 + Math.sin(time * 2) * 12;

	if (controls.BACK)
		MusicBeatState.switchState(new MainMenuState());
}

function beatHit(beat:Int)
{
	// called every beat when the Conductor is running
}
