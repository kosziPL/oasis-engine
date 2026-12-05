package backend.managers;

import flixel.util.FlxColor;
import haxe.Json;
import sys.io.File;

typedef Package = {
	var name: String;
	var description: String;
	var icon: String;

	var version: String;
	var author: String;

	var website: Null<String>;
	var color: Null<FlxColor>;
}

class PackageManager
{
	var pkg: Package;

//	public function new(pkg: Package) {
//		pkg = this.pkg;     Man wtf just did I do
//	}


}
