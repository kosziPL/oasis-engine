package backend.tweak.tweens;

class PixelEase
{
	// I can deal with anyone for 1 million dollars that this shit will be used only for pixel stages LMAO

	public static function wrap(
		ease: Float->Float,
		steps:Int = 12
	):Float->Float {
		if (steps <= 0)
			throw "PixelEase: steps must be positive.";

		return function(t:Float):Float
		{
			return Math.round(ease(t) * steps) / steps;
		};
	}

	public static inline function snap(value:Float, step:Float): Float {
		if (step <= 0 || !Math.isFinite(step))
			throw "PixelEase: Invalid step value.";

		return Math.round(value / step) * step;
	}
}
