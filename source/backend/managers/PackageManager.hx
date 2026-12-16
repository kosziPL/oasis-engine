package backend.managers;

import flixel.util.FlxColor;
import haxe.Json;
import sys.io.File;
import openfl.utils.AssetType;

typedef Package = {
	var name: String;
	var description: String;

	var version: String;
	var author: Array<String>;

	var window_name: Null<String>;
	var website: Null<String>;
	var color: Null<FlxColor>;

	var discord_rpc: Null<String>;		// placeholder value at this moment
}

class PackageManager
{
//	public function new(pkg: Package) {
//		pkg = this.pkg;     Man wtf just did I do
//	}

	 public static function createPackage(id: String): Null<Package> {
		 if (ContentManager.isContentExist(id)) {
			 var jsonPath = ContentManager.getContentPath(id) + "/package.json";

			 if (Path.fileExists(jsonPath, AssetType.TEXT)) {
				 try {
					 var json = File.getContent(jsonPath);
					 var jsonContent = Json.parse(json);

					 return {
						 name: jsonContent.name,
						 description: jsonContent.description,
						 version: jsonContent.version,
						 author: jsonContent.author,
						 window_name: jsonContent.window_name,
						 website: jsonContent.website,
						 color: jsonContent.color,
						 discord_rpc: jsonContent.discord_rpc
					 }
				 }
				 catch (e:Dynamic) {
					 trace('Failed to load package "${id}: ${e}');
				 }

				 return {
					 name: "Unknown mod",
					 description: "",
					 version: "0",
					 author: ["unknown"],
					 window_name: null,
					 website: null,
					 color: null,
					 discord_rpc: null
				 };
			 }
		 }

		 return null;
	 }
}
