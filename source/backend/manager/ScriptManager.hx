package backend.manager;

import haxe.io.Path as FilePath;
import sys.FileSystem;

using StringTools;

enum ScriptType {
	SCRIPT;
	SONG;
	STAGE;
	EVENT;
	NOTE_TYPE;
}

enum FormatType {
	LUA;
	HSCRIPT;
}

typedef Scripts = {
	var lua: Map<ScriptType, Array<String>>;
	var hscript: Map<ScriptType, Array<String>>;
}

class ScriptManager
{
	private static final LUA_SUFFIX = ".lua";
	private static final HSCRIPT_SUFFIX = ".hx";

	private static var scripts: Map<String, Scripts> = [];

	public static function register(packageId: String, type: FormatType, script: String): Void {
		if (!ContentManager.isContentExist(packageId) || script == null || script.length == 0)
			return;

		var suffix = type == LUA ? LUA_SUFFIX : HSCRIPT_SUFFIX;
		var otherSuffix = type == LUA ? HSCRIPT_SUFFIX : LUA_SUFFIX;
		if (script.endsWith(otherSuffix))
			return;
		if (!script.endsWith(suffix))
			script += suffix;

		script = FilePath.normalize(script);
		var folders: Map<String, ScriptType> = [
			"scripts" => SCRIPT,
			"data" => SONG,
			"stages" => STAGE,
			"events" => EVENT,
			"notetypes" => NOTE_TYPE
		];

		var packagePath = ContentManager.getContentPath(packageId);
		for (folder => scriptType in folders) {
			var relativePath = script.indexOf("/") == -1 ? folder + "/" + script : script;
			if (!relativePath.startsWith(folder + "/"))
				continue;
			if (scriptType == SONG && relativePath.split("/").length < 3)
				continue;

			var scriptPath = FilePath.join([packagePath, relativePath]);
			if (!FileSystem.exists(scriptPath) || FileSystem.isDirectory(scriptPath))
				continue;

			var packageScripts = scripts.get(packageId);
			if (packageScripts == null) {
				packageScripts = {lua: [], hscript: []};
				scripts.set(packageId, packageScripts);
			}

			var formatScripts = type == LUA ? packageScripts.lua : packageScripts.hscript;
			var registered = formatScripts.get(scriptType);
			if (registered == null) {
				registered = [];
				formatScripts.set(scriptType, registered);
			}

			if (!registered.contains(scriptPath))
				registered.push(scriptPath);
		}
	}
}
