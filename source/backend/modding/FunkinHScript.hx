package backend.modding;

#if hscript
import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxTimer;
import hscript.Interp;
import hscript.Parser;
import object.Character;
import state.PlayState;
import state.substate.CustomSubstate;
import ui.Alphabet;

#if (!flash && sys)
import flixel.addons.display.FlxRuntimeShader;
#end

class FunkinHScript
{
	public final scriptName:String;
	public final packageId:Null<String>;
	public final interp:Interp;
	private final parser:Parser;

	public var variables(get, never):Map<String, Dynamic>;

	public function new(scriptName:String = 'hscript', ?packageId:String, ?game:PlayState)
	{
		this.scriptName = scriptName;
		this.packageId = packageId;

		parser = new Parser();
		parser.allowTypes = true;
		interp = new Interp();

		bindEngineAPI(game);
	}

	inline function get_variables():Map<String, Dynamic>
	{
		return interp.variables;
	}

	function bindEngineAPI(game:PlayState):Void
	{
		variables.set('FlxG', FlxG);
		variables.set('FlxSprite', FlxSprite);
		variables.set('FlxCamera', FlxCamera);
		variables.set('FlxTimer', FlxTimer);
		variables.set('FlxTween', FlxTween);
		variables.set('FlxEase', FlxEase);
		variables.set('PlayState', PlayState);
		variables.set('game', game);
		variables.set('Path', Path);
		variables.set('Conductor', Conductor);
		variables.set('ClientPrefs', ClientPrefs);
		variables.set('Character', Character);
		variables.set('Alphabet', Alphabet);
		variables.set('CustomSubstate', CustomSubstate);
		#if (!flash && sys)
		variables.set('FlxRuntimeShader', FlxRuntimeShader);
		#end
		variables.set('ShaderFilter', openfl.filters.ShaderFilter);
		variables.set('StringTools', StringTools);

		if (game != null)
		{
			// Gameplay variables are shared by scripts attached to the same PlayState.
			variables.set('setVar', function(name:String, value:Dynamic):Void
			{
				game.variables.set(name, value);
			});
			variables.set('getVar', function(name:String):Dynamic
			{
				return game.variables.get(name);
			});
			variables.set('removeVar', function(name:String):Bool
			{
				return game.variables.remove(name);
			});
		}
	}

	public function execute(code:String):Dynamic
	{
		parser.line = 1;
		return interp.execute(parser.parseString(code, scriptName));
	}

	public function call(name:String, args:Array<Dynamic>):Dynamic
	{
		var callback = variables.get(name);
		if (!Reflect.isFunction(callback)) return null;

		return Reflect.callMethod(null, callback, args);
	}
}
#end
