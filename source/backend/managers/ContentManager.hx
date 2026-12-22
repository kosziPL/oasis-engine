package backend.managers;

import backend.managers.Path;
import openfl.utils.AssetType;
import sys.FileSystem;
import flixel.util.FlxSignal;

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
	public static var contentFolder: String = "/assets/content/";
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
		var dirs = FileSystem.readDirectory(contentFolder);

		for (i in 0...dirs.length) {
			// 1. VALIDATION CHECK
			if (dirs[i] == "/priotiry.json")		// I know that I named it dirs, cuz don't get me wrong. I just have a small brain
				continue;

			if (!Path.fileExists(contentFolder + dirs[i] + "/package.json", AssetType.TEXT))
				continue;

			// 2. Don't let copies to be shown on the list again
			if (isContentExist(dirs[i]))
				continue;

			// After all, push to main tab
			contentArray.push({
				id: dirs[i],
				path: contentFolder + dirs[i]
			});
		}
	}

	public static function registerPackage(id: String) {
		if (isContentExist(id)) {
			return;
		}

		contentArray.push({
			id: id,
			path: contentFolder + id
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
