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
	static var packageRegistry: Map<String, Package> = [];

//	public function new(pkg: Package) {
//		pkg = this.pkg;     Man wtf just did I do
//	}

	public static function init() {
		ContentManager.registerAllPackages();

		var pkgs = ContentManager.getAllContent();

		for (pkg in pkgs) {
			createPackage(pkg);
		}

		ContentManager.onPackagesChanged.add(syncPackages);
	}

	 public static function createPackage(id: String): Void {
		 if (ContentManager.isContentExist(id)) {
			 var jsonPath = ContentManager.getContentPath(id) + "/package.json";

			 if (Path.fileExists(jsonPath, AssetType.TEXT)) {
				 try {
					 var json = File.getContent(jsonPath);
					 var jsonContent = Json.parse(json);

					 packageRegistry.set(
						 id,
						 {
							 name: jsonContent.name,
							 description: jsonContent.description,
							 version: jsonContent.version,
							 author: jsonContent.author,
							 window_name: jsonContent.window_name,
							 website: jsonContent.website,
							 color: jsonContent.color,
							 discord_rpc: jsonContent.discord_rpc
						 }
					 );

				 }
				 catch (e:Dynamic) {
					 trace('Failed to load package "${id}: ${e}');
				 }
			 }
		 }
	 }

	public static function syncPackages(changes: PackageChanges) {
		for (pack in changes.added) {
			createPackage(pack);
		}

		for (pack in changes.removed) {
			packageRegistry.remove(pack);
		}
	}
}
