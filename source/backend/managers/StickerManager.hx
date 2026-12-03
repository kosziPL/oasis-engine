package backend.managers;

#if sys
import sys.FileSystem;
#end

using StringTools;

typedef StickerAssets = {
	var images:Array<String>;
	var sounds:Array<String>;
}

/** Select one sticker set and retain exact paths across a state change. */
class StickerManager
{
	public static function load(pack:String):StickerAssets
	{
		var directories:Array<String> = [];
		#if MODS_ALLOWED
		if (pack != null && pack.length > 0)
			directories.push(Path.mods(pack + '/'));
		for (mod in Path.getGlobalMods()) {
			var directory = Path.mods(mod + '/');
			if (!directories.contains(directory)) directories.push(directory);
		}
		#end
		directories.push(Path.getPreloadPath());

		var images:Array<String> = [];
		var sounds:Array<String> = [];
		for (directory in directories) {
			if (images.length == 0) images = listFiles(directory + 'images/stickers/', 'png');
			if (sounds.length == 0) sounds = listFiles(directory + 'sounds/stickers/', Path.SOUND_EXT);
			if (images.length > 0 && sounds.length > 0) break;
		}
		if (images.length == 0) {
			trace('No stickers found for content pack "' + pack + '"; using the engine logo.');
			images.push(Path.getPreloadPath('images/logo.png'));
		}
		return {images: images, sounds: sounds};
	}

	static function listFiles(directory:String, extension:String):Array<String>
	{
		var files:Array<String> = [];
		#if sys
		if (FileSystem.exists(directory) && FileSystem.isDirectory(directory)) {
			for (name in FileSystem.readDirectory(directory)) {
				var path = directory + name;
				if (!FileSystem.isDirectory(path) && name.toLowerCase().endsWith('.' + extension))
					files.push(path);
			}
		}
		#end
		files.sort(Reflect.compare);
		return files;
	}
}
