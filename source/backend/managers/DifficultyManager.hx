package backend.managers;

#if MODS_ALLOWED
import sys.FileSystem;
#end

using StringTools;

class DifficultyManager
{
	public static var defaultDifficulties:Array<String> = ['Easy', 'Normal', 'Hard'];
	public static var defaultDifficulty:String = 'Normal';
	public static var difficulties(default, null):Array<String> = [];

	public static function reset():Void
	{
		difficulties = defaultDifficulties.copy();
	}

	/** Story mode shares the week's difficulty list across all songs. */
	public static function loadForWeek(configured:String, preferred:String):Int
	{
		difficulties = parseList(configured);
		if (difficulties.length == 0) reset();
		return selectedIndex(preferred, defaultDifficulty);
	}

	/** Freeplay keeps the list empty when the selected song has no charts. */
	public static function loadForSong(songName:String, configured:String, preferred:String):Int
	{
		difficulties = getAvailableDifficulties(songName);
		if (difficulties.length == 0) return 0;

		var overrides = parseList(configured);
		if (overrides.length > 0) difficulties = overrides;
		return selectedIndex(preferred);
	}

	static function parseList(configured:String):Array<String>
	{
		if (configured == null) return [];
		var names:Array<String> = [];
		for (entry in configured.split(','))
		{
			var name = entry.trim();
			if (name.length > 0) names.push(name);
		}
		return names;
	}

	static function selectedIndex(preferred:String, ?fallback:String):Int
	{
		var index = difficulties.indexOf(preferred);
		if (index < 0 && fallback != null) index = difficulties.indexOf(fallback);
		return index < 0 ? 0 : index;
	}

	public static function wrapIndex(index:Int):Int
	{
		var count = difficulties.length;
		if (count == 0) return 0;
		var wrapped = index % count;
		return wrapped < 0 ? wrapped + count : wrapped;
	}

	public static function getDifficultyFilePath(index:Int):String
	{
		var name = difficulties[index];
		if (name == null || name == defaultDifficulty) return '';
		return Path.formatToSongPath('-' + name);
	}

	public static function difficultyString(index:Int):String
	{
		var name = difficulties[index];
		return name == null ? '' : name.toUpperCase();
	}

	public static function getAvailableDifficulties(songName:String):Array<String>
	{
		var found:Array<String> = [];
		#if MODS_ALLOWED
		var song = Path.formatToSongPath(songName);
		var folder = 'data/$song/';
		var directories = [Path.getPreloadPath(folder)];
		for (mod in Path.getGlobalMods())
			directories.push(Path.mods('$mod/$folder'));

		var current = Path.currentModDirectory;
		if (current != null && current.length > 0)
		{
			var directory = Path.mods('$current/$folder');
			if (!directories.contains(directory)) directories.unshift(directory);
		}

		for (directory in directories)
		{
			if (!FileSystem.exists(directory) || !FileSystem.isDirectory(directory)) continue;
			for (file in FileSystem.readDirectory(directory))
			{
				if (!file.endsWith('.json') && !file.endsWith('.bson')) continue;
				if (file.endsWith('events.json') || file.endsWith('picospeaker.json')) continue;

				var base = file.substr(0, file.length - 5);
				var name = defaultDifficulty;
				if (base != song)
				{
					if (!base.startsWith(song + '-')) continue;
					var suffix = base.substr(song.length + 1);
					if (suffix.length == 0) continue;
					name = suffix.charAt(0).toUpperCase() + suffix.substr(1).toLowerCase();
				}
				if (!found.contains(name)) found.push(name);
			}
		}
		found.sort(compareDifficulties);
		#end
		return found;
	}

	static function compareDifficulties(a:String, b:String):Int
	{
		var left = defaultDifficulties.indexOf(a);
		var right = defaultDifficulties.indexOf(b);
		if (left < 0 && right < 0) return Reflect.compare(a, b);
		if (left < 0) return 1;
		if (right < 0) return -1;
		return left - right;
	}
}
