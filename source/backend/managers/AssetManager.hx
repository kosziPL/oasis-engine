package backend.managers;

import sys.FileSystem;
import sys.io.File;
import flixel.FlxG;
import flixel.graphics.FlxGraphic;
import flixel.graphics.frames.FlxAtlasFrames;
import openfl.utils.Assets as OpenFlAssets;
import openfl.utils.AssetType;
import openfl.display.BitmapData;
import flash.media.Sound;
import haxe.Json;

using StringTools;

/**
 * A central handler for resolving all asset paths properly.
 * Supports a fallback system: priority.json > current mod > global mods > engine assets > openfl library.
 */
class AssetManager
{
	public static var priorityAssets:Map<String, String> = null;

	public static function init()
	{
		loadPriorityJson();
	}

	public static function loadPriorityJson()
	{
		if (priorityAssets != null) return;
		priorityAssets = new Map<String, String>();
		
		var path = Path.mods('priority.json');
		if (FileSystem.exists(path))
		{
			try
			{
				var data = Json.parse(File.getContent(path));
				var fields = Reflect.fields(data);
				for (f in fields)
				{
					priorityAssets.set(f, Reflect.field(data, f));
				}
			}
			catch (e:Dynamic)
			{
				trace('Error parsing priority.json: ' + e);
			}
		}
	}

	/**
	 * Main resolver for finding the correct file path.
	 * `key` is the relative path inside the folder, e.g. "BOYFRIEND.png"
	 * `folder` is the category folder, e.g. "images" or "sounds"
	 * `library` is the OpenFL library, e.g. "shared"
	 */
	public static function getPath(key:String, folder:String = '', library:String = null):String
	{
		var fullKey = (folder != '' && folder != null ? folder + '/' : '') + key;

		#if MODS_ALLOWED
		init(); // ensure priority json is loaded

		// 0. Engine assets take precedence when no content pack is selected.
		if (Path.currentModDirectory == null || Path.currentModDirectory == '')
		{
			var basePath = Path.getPreloadPath(fullKey);
			if (FileSystem.exists(basePath)) return basePath;
		}

		// 1. Priority JSON
		if (priorityAssets != null && priorityAssets.exists(fullKey))
		{
			var mod = priorityAssets.get(fullKey);
			var path = Path.mods(mod + '/' + fullKey);
			if (FileSystem.exists(path)) return path;
		}

		// 2. Current Mod
		if (Path.currentModDirectory != null && Path.currentModDirectory.length > 0)
		{
			var path = Path.mods(Path.currentModDirectory + '/' + fullKey);
			if (FileSystem.exists(path)) return path;
		}

		// 4. Global Mods
		for (mod in Path.getGlobalMods())
		{
			var path = Path.mods(mod + '/' + fullKey);
			if (FileSystem.exists(path)) return path;
		}

		#end

		// 5. Engine assets are the fallback for content packs.
		var basePath = Path.getPreloadPath(fullKey);
		if (FileSystem.exists(basePath)) return basePath;

		// 5. OpenFL Asset Path
		if (library != null && library != "preload" && library != "default")
		{
			return '$library:assets/engine/$library/$fullKey';
		}
		if (Path.currentLevel != null && Path.currentLevel != "shared")
		{
			var levelID = '${Path.currentLevel}:assets/engine/${Path.currentLevel}/$fullKey';
			if (OpenFlAssets.exists(levelID)) return levelID;
		}
		var sharedID = 'shared:assets/engine/shared/$fullKey';
		if (OpenFlAssets.exists(sharedID)) return sharedID;
		
		return basePath;
	}

	public static function getGraphic(key:String, library:String = null):FlxGraphic
	{
		return getGraphicFromPath(getPath(key + '.png', 'images', library));
	}

	/** Load an already resolved asset without selecting a different content pack. */
	public static function getGraphicFromPath(path:String):FlxGraphic
	{
		if (Path.currentTrackedAssets.exists(path))
		{
			if (!Path.localTrackedAssets.contains(path))
			{
				Path.localTrackedAssets.push(path);
			}
			return Path.currentTrackedAssets.get(path);
		}

		var newGraphic:FlxGraphic = null;
		
		// If it exists natively on the filesystem (not an OpenFL prefixed string)
		if (FileSystem.exists(path))
		{
			var bitmap = BitmapData.fromFile(path);
			if (bitmap != null)
			{
				newGraphic = FlxGraphic.fromBitmapData(bitmap, false, path);
			}
		}
		else if (OpenFlAssets.exists(path, IMAGE))
		{
			// Fallback to OpenFL cache (which understands 'shared:' etc.)
			newGraphic = FlxG.bitmap.add(path, false, path);
		}

		return __finalizeGraphic(newGraphic, path);
	}

	public static function getGraphicFromBitmapData(bitmap:BitmapData, path:String):FlxGraphic
	{
		if (Path.currentTrackedAssets.exists(path))
		{
			if (!Path.localTrackedAssets.contains(path)) Path.localTrackedAssets.push(path);
			return Path.currentTrackedAssets.get(path);
		}

		var newGraphic:FlxGraphic = null;
		if (bitmap != null)
		{
			try {
				newGraphic = FlxGraphic.fromBitmapData(bitmap, false, path);
			} catch (e:Dynamic) {
				trace('getGraphicFromBitmapData: FlxGraphic.fromBitmapData THREW: ' + e);
			}
		}
		return __finalizeGraphic(newGraphic, path);
	}

	private static function __finalizeGraphic(newGraphic:FlxGraphic, path:String):FlxGraphic
	{
		if (newGraphic != null)
		{
			// ---- GPU CACHING ----
			if (ClientPrefs.gpuCaching) {
				// Upload tekstury do VRAM
				newGraphic.bitmap.getTexture(openfl.Lib.current.stage.context3D);
				newGraphic.bitmap.disposeImage();
			}

			newGraphic.persist = true;
			
			for (coreKey in Path.coreAssetsToKeep) {
				if (path.endsWith('/' + coreKey + '.png') || path.endsWith('\\' + coreKey + '.png')) {
					Path.excludeAsset(path);
					break;
				}
			}

			Path.currentTrackedAssets.set(path, newGraphic);
			Path.localTrackedAssets.push(path);
		}
		else
		{
			trace('AssetManager could not load graphic: ' + path);
		}
		return newGraphic;
	}

	public static function getSparrowAtlas(key:String, library:String = null):FlxAtlasFrames
	{
		var graphic = getGraphic(key, library);
		if (graphic == null) return null;

		var xmlPath = getPath(key + '.xml', 'images', library);
		var xmlData:String = "";

		if (FileSystem.exists(xmlPath))
		{
			xmlData = File.getContent(xmlPath);
		}
		else if (OpenFlAssets.exists(xmlPath, TEXT))
		{
			xmlData = OpenFlAssets.getText(xmlPath);
		}

		if (xmlData == null || xmlData.length == 0) return null;
		
		return FlxAtlasFrames.fromSparrow(graphic, xmlData);
	}

	public static function getPackerAtlas(key:String, library:String = null):FlxAtlasFrames
	{
		var graphic = getGraphic(key, library);
		if (graphic == null) return null;

		var txtPath = getPath(key + '.txt', 'images', library);
		var txtData:String = "";

		if (FileSystem.exists(txtPath))
		{
			txtData = File.getContent(txtPath);
		}
		else if (OpenFlAssets.exists(txtPath, TEXT))
		{
			txtData = OpenFlAssets.getText(txtPath);
		}

		if (txtData == null || txtData.length == 0) return null;
		
		return FlxAtlasFrames.fromSpriteSheetPacker(graphic, txtData);
	}

	public static function precacheSound(key:String, ?library:String):Void
	{
		getSound(key, 'sounds', library);
	}

	public static function precacheMusic(key:String, ?library:String):Void
	{
		getSound(key, 'music', library);
	}

	public static function getSound(key:String, folder:String = 'sounds', library:String = null):Sound
	{
		return getSoundFromPath(getPath(key + '.' + Path.SOUND_EXT, folder, library));
	}

	public static function getSoundFromPath(path:String):Sound
	{
		if (Path.currentTrackedSounds.exists(path))
		{
			if (!Path.localTrackedAssets.contains(path))
			{
				Path.localTrackedAssets.push(path);
			}
			return Path.currentTrackedSounds.get(path);
		}
		
		var sound:Sound = null;
		if (FileSystem.exists(path))
		{
			sound = Sound.fromFile(path);
		}
		else
		{
			// Try OpenFL Sound Cache
			// Note: OpenFL expects sounds to sometimes not have the 'assets/' prefix if they are cached peculiarly,
			// but we will pass the exact path.
			if (OpenFlAssets.exists(path, SOUND) || OpenFlAssets.exists(path, MUSIC)) {
				sound = OpenFlAssets.getSound(path);
			}
		}

		return __finalizeSound(sound, path);
	}

	public static function getSoundFromAudioBuffer(buffer:lime.media.AudioBuffer, path:String):Sound
	{
		if (Path.currentTrackedSounds.exists(path))
		{
			if (!Path.localTrackedAssets.contains(path)) Path.localTrackedAssets.push(path);
			return Path.currentTrackedSounds.get(path);
		}

		var sound:Sound = null;
		if (buffer != null) {
			try {
				sound = Sound.fromAudioBuffer(buffer);
			} catch (e:Dynamic) {
				trace('getSoundFromAudioBuffer: Sound.fromAudioBuffer THREW: ' + e);
			}
		}
		return __finalizeSound(sound, path);
	}

	private static function __finalizeSound(sound:Sound, path:String):Sound
	{
		if (sound != null) {
			Path.currentTrackedSounds.set(path, sound);
			Path.localTrackedAssets.push(path);
			
			for (coreKey in Path.coreAssetsToKeep) {
				if (path.endsWith('/' + coreKey + '.ogg') || path.endsWith('\\' + coreKey + '.ogg')) {
					Path.excludeAsset(path);
					break;
				}
			}
		}
		return sound;
	}

	public static function getText(key:String, folder:String = 'data', library:String = null):String
	{
		var path = getPath(key, folder, library);

		if (FileSystem.exists(path))
		{
			return File.getContent(path);
		}
		else if (OpenFlAssets.exists(path, TEXT))
		{
			return OpenFlAssets.getText(path);
		}
		
		return null;
	}

	public static function fileExists(key:String, folder:String = '', type:AssetType = TEXT, library:String = null):Bool
	{
		var path = getPath(key, folder, library);
		if (FileSystem.exists(path)) return true;
		return OpenFlAssets.exists(path, type);
	}
}
