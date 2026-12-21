package backend.util;

class MathUtil
{
	public static inline function quantize(value:Float, snap:Float):Float
	{
		return Math.fround(value * snap) / snap;
	}

	public static inline function boundTo(value:Float, min:Float, max:Float):Float
	{
		return Math.max(min, Math.min(max, value));
	}
}
