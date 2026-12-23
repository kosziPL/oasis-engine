package backend.manager;

import sys.FileSystem;
import flixel.util.FlxSignal;

using Lambda;

typedef PackageChanges = {
	var added:Array<String>;
	var removed:Array<String>;
}

typedef ContentPackage = {
	var id: String;
	var path: String;
}

class ContentManager
{
	public static var contentFolder: String = "assets/content/";
	public static var contentArray: Array<ContentPackage> = [];

	public static var onPackagesChanged(default, null): FlxTypedSignal<PackageChanges->Void> = new FlxTypedSignal();
	public static var onPackagesRefreshed(default, null): FlxSignal = new FlxSignal();

	public static function getAllContent(): Array<String> {
		var contentIds:Array<String> = [];

		for (i in 0...contentArray.length) {
			contentIds.push(contentArray[i].id);
		}

		return contentIds;
	}

	public static function getContentPath(id: String): String {
		var index = findPackage(id);

		if (index == -1)
			return "";

		return contentArray[index].path;
	}

	public static function isContentExist(id: String): Bool {
		var i = 0;
		while (i < contentArray.length && id != contentArray[i].id) {
			i++;
		}

		return i < contentArray.length;
	}

	public static function registerAllPackages() {
		if (!FileSystem.exists(contentFolder) || !FileSystem.isDirectory(contentFolder))
			return;

		for (folder in FileSystem.readDirectory(contentFolder))
			registerPackage(folder);
	}

	public static function registerPackage(id: String) {
		if (isContentExist(id))
			return;
		#if MODS_ALLOWED
		if (Path.ignoreModFolders.contains(id.toLowerCase()))
			return;
		#end

		var packagePath = haxe.io.Path.join([contentFolder, id]);
		if (!FileSystem.exists(packagePath) || !FileSystem.isDirectory(packagePath))
			return;

		// Legacy content folders can exist without a manifest.
		contentArray.push({
			id: id,
			path: packagePath
		});
	}

	public static function refreshPackages() {
		var prev = contentArray;

		contentArray = [];
		registerAllPackages();

		var changes = getPackageChanges(prev);

		if (changes.added.length > 0 || changes.removed.length > 0)
			onPackagesChanged.dispatch(changes);

		onPackagesRefreshed.dispatch();
	}

	public static function getPackageChanges(prev: Array<ContentPackage>): PackageChanges {
		var added:Array<String> = [];
		var removed:Array<String> = [];

		for (pack in prev) {
			if (!isContentExist(pack.id))
				removed.push(pack.id);
		}

		for (pack in contentArray) {
			if (!prev.exists(p -> p.id == pack.id))
				added.push(pack.id);
		}

		return {
			added: added,
			removed: removed
		}
	}

	private static function hasPackagesChanged(prev: Array<ContentPackage>): Bool {
		if (prev.length != contentArray.length)
			return true;

		for (pack in prev)
			if (!isContentExist(pack.id))
				return true;

		return false;
	}

	public static function findPackage(id: String): Int {
		if (isContentExist(id)) {
			var i = 0;
			while (i < contentArray.length && id != contentArray[i].id) {
				i++;
			}

			return i;
		}

		return -1;
	}
}
