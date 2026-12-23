package backend.manager;

import backend.manager.ContentManager.PackageChanges;
import flixel.util.FlxColor;
import haxe.Json;
import sys.FileSystem;
import sys.io.File;

typedef PackageDiscordRPC = {
	var app_id: Null<String>;
	var in_dev: Bool;
}

typedef Package = {
	var name: String;
	var description: String;

	var version: String;
	var author: Array<String>;

	var window_name: Null<String>;
	var website: Null<String>;
	var color: Null<FlxColor>;

	var discord_rpc: Null<PackageDiscordRPC>;
	var restart: Bool;
	var runsGlobally: Bool;
	var disable_base_game: Bool;
	@:optional var default_note_asset_name: String;
}

class PackageManager
{
	private static var packageRegistry: Map<String, Package> = [];
	private static var initialized: Bool = false;

	public static function init(): Void {
		if (initialized)
			return;

		initialized = true;
		ContentManager.onPackagesChanged.add(syncPackages);
		ContentManager.onPackagesRefreshed.add(reloadPackages);
		ContentManager.refreshPackages();
	}

	public static function refresh(): Void {
		if (!initialized)
			init();
		else
			ContentManager.refreshPackages();
	}

	public static function getPackage(id: String): Null<Package> {
		init();
		if (id == null || id.length == 0)
			return null;
		if (!packageRegistry.exists(id))
			createPackage(id);
		return packageRegistry.get(id);
	}

	public static function createPackage(id: String): Void {
		if (!ContentManager.isContentExist(id))
			return;

		var packagePath = ContentManager.getContentPath(id);
		var data: Dynamic = readManifest(packagePath + "/package.json");
		if (data == null)
			data = readManifest(packagePath + "/pack.json");
		if (data == null)
			data = {};

		var authors: Array<String> = [];
		if (Std.isOfType(data.author, Array)) {
			for (author in (cast data.author : Array<Dynamic>)) {
				if (Std.isOfType(author, String))
					authors.push(author);
			}
		}

		var discordRPC: Null<PackageDiscordRPC> = null;
		if (data.discord_rpc != null && Reflect.isObject(data.discord_rpc) && !Std.isOfType(data.discord_rpc, String) && !Std.isOfType(data.discord_rpc, Array)) {
			discordRPC = {
				app_id: data.discord_rpc.app_id != null ? Std.string(data.discord_rpc.app_id) : null,
				in_dev: data.discord_rpc.in_dev == true
			};
		}

		var name = readString(data.name);
		var description = readString(data.description);
		var version = readString(data.version);
		packageRegistry.set(id, {
			name: name != null && name != "Name" ? name : id,
			description: description != null && description != "Description" ? description : "No description provided.",
			version: version != null ? version : "",
			author: authors,
			window_name: readString(data.window_name),
			website: readString(data.website),
			color: parseColor(data.color),
			discord_rpc: discordRPC,
			restart: data.restart == true,
			runsGlobally: data.runsGlobally == true,
			disable_base_game: data.disable_base_game == true,
			default_note_asset_name: readString(data.default_note_asset_name)
		});
	}

	private static function readManifest(path: String): Dynamic {
		if (!FileSystem.exists(path) || FileSystem.isDirectory(path))
			return null;

		try {
			var data:Dynamic = Json.parse(File.getContent(path));
			if (data != null && Reflect.isObject(data) && !Std.isOfType(data, Array) && !Std.isOfType(data, String))
				return data;
		} catch (error: Dynamic) {
			trace('Failed to load package manifest "$path": $error');
		}
		return null;
	}

	private static function readString(value: Dynamic): Null<String> {
		return Std.isOfType(value, String) && value != "" ? value : null;
	}

	private static function parseColor(color: Dynamic): Null<FlxColor> {
		if (Std.isOfType(color, Array)) {
			var channels: Array<Dynamic> = cast color;
			if (channels.length >= 3 && Std.isOfType(channels[0], Int) && Std.isOfType(channels[1], Int) && Std.isOfType(channels[2], Int))
				return FlxColor.fromRGB(channels[0], channels[1], channels[2]);
		}
		if (Std.isOfType(color, String))
			return FlxColor.fromString(color);
		if (Std.isOfType(color, Int))
			return cast color;
		return null;
	}

	public static function syncPackages(changes: PackageChanges): Void {
		for (id in changes.removed)
			packageRegistry.remove(id);
		for (id in changes.added)
			createPackage(id);
	}

	private static function reloadPackages(): Void {
		packageRegistry = [];
		for (id in ContentManager.getAllContent())
			createPackage(id);
	}
}
