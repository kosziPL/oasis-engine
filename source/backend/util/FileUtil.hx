package backend.util;

#if sys
import sys.FileSystem;
import sys.io.File;
#else
import openfl.utils.Assets;
#end

using StringTools;

class FileUtil
{
	/** Reads a text list, trimming each line and preserving blank lines inside it. */
	public static function readLines(path:String):Array<String>
	{
		#if sys
		if (!FileSystem.exists(path)) return [];
		return splitLines(File.getContent(path));
		#else
		if (!Assets.exists(path)) return [];
		return splitLines(Assets.getText(path));
		#end
	}

	public static function splitLines(text:String):Array<String>
	{
		return [for (line in text.trim().split('\n')) line.trim()];
	}
}
