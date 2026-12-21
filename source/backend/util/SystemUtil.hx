package backend.util;

class SystemUtil
{
	public static function openURL(url:String):Void
	{
		#if linux
		Sys.command('/usr/bin/xdg-open', [url]);
		#else
		flixel.FlxG.openURL(url);
		#end
	}
}
