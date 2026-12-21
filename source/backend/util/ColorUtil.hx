package backend.util;

import flixel.FlxSprite;
import flixel.util.FlxColor;

class ColorUtil
{
	public static function dominantColor(sprite:FlxSprite):Int
	{
		var counts:Map<Int, Int> = [];
		for (x in 0...sprite.frameWidth)
		{
			for (y in 0...sprite.frameHeight)
			{
				var color = sprite.pixels.getPixel32(x, y);
				if (color == 0) continue;
				counts[color] = counts.exists(color) ? counts[color] + 1 : 1;
			}
		}

		// Ignore black outlines unless there is no other color.
		var dominant:Int = FlxColor.BLACK;
		var highest = 0;
		for (color => count in counts)
		{
			if (color != FlxColor.BLACK && count >= highest)
			{
				dominant = color;
				highest = count;
			}
		}
		return dominant;
	}
}
