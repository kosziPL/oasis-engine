package backend.manager;

#if MODS_ALLOWED
import backend.util.FileUtil;
#end

enum ContentType {
	BOYFRIEND;		// if 'bf' is a selected character
	GIRLFRIEND;		// if 'gf' is a selected character

	FREAKYMENU;
	MENU_UI;
	MENU_BACKGROUND;
	MENU_SOUNDS;
	FONT;
	NOTE_SKIN;
	NOTE_SPLASH;
	COUNTDOWN;
	RATING_SKIN;
	COMBO_NUM_SKIN;

	GAME_UI;
	GAME_OVER_MUSIC;
}

class ContentPriority
{
	// From top to bottom. packageId is a value
	private static var modPriority:Array<String> = [];

	private static var priorityRegistry:Map<ContentType, String> = [];

	#if MODS_ALLOWED
	public static function refresh():Void {
		PackageManager.refresh();
		var available = ContentManager.getAllContent();
		var listed:Array<String> = [];
		var priority:Array<String> = [];

		for (line in FileUtil.readLines("customList.txt")) {
			var entry = line.split("|");
			var id = entry[0];
			if (entry.length < 2 || !available.contains(id) || listed.contains(id))
				continue;

			listed.push(id);
			if (entry[1] == "1")
				priority.push(id);
		}

		// Newly discovered packages are enabled by default in the mods menu.
		for (id in available) {
			if (!listed.contains(id))
				priority.push(id);
		}

		modPriority = priority;
	}

	public static function getModPriority():Array<String> {
		return modPriority.copy();
	}
	#end

}
