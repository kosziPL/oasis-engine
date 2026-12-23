package backend;

#if MODS_ALLOWED
import sys.io.File;
import sys.FileSystem;
#else
import openfl.utils.Assets;
#end
import haxe.Json;
import haxe.format.JsonParser;

using StringTools;

typedef StageFile = {
    var directory:String;
    var defaultZoom:Float;
    var isPixelStage:Bool;

    var boyfriend:Array<Float>;
    var girlfriend:Array<Float>;
    var opponent:Array<Float>;
    var hide_girlfriend:Bool;

    var camera_boyfriend:Array<Float>;
    var camera_opponent:Array<Float>;
    var camera_girlfriend:Array<Float>;
    var camera_speed:Float;

    @:optional var comboX:Float;
    @:optional var comboY:Float;
    @:optional var rateX:Float;
    @:optional var rateY:Float;
}

class StageData {
	public static var forceNextDirectory:String = null;
	public static function loadDirectory(SONG:SwagSong) {
		var stage = VanillaWeekHandler.resolveStage(SONG.song, SONG.stage);
		var stageFile:StageFile = getStageFile(stage);
		if(stageFile == null) { //preventing crashes
			forceNextDirectory = '';
		} else {
			forceNextDirectory = stageFile.directory;
		}
	}

	public static function getStageFile(stage:String):StageFile {
		var rawJson:String = null;
		var path:String = Path.getPreloadPath('stages/' + stage + '.json');

		#if MODS_ALLOWED
		var modPath:String = Path.modFolders('stages/' + stage + '.json');
		if(FileSystem.exists(modPath)) {
			rawJson = File.getContent(modPath);
		} else if(FileSystem.exists(path)) {
			rawJson = File.getContent(path);
		}
		#else
		if(Assets.exists(path)) {
			rawJson = Assets.getText(path);
		}
		#end
		else
		{
			return null;
		}
		return cast Json.parse(rawJson);
	}
}