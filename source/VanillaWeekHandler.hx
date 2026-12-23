package;

import backend.PlayerSettings;

import backend.util.FileUtil;
import backend.handler.CutsceneHandler;
import backend.animateatlas.AtlasFrameMaker;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.addons.effects.FlxTrail;
import flixel.addons.text.FlxTypeText;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.group.FlxSpriteGroup;
import flixel.system.FlxSound;
import flixel.text.FlxText;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import flixel.util.FlxSort;
import flixel.util.FlxTimer;
import object.BGSprite;
import object.Character;
import state.PlayState;
import state.substate.GameOverSubstate;
import ui.Achievements;

using StringTools;

// Temporary home for the built-in weeks until the content pack can script them.
class VanillaWeekHandler
{
	public var game:PlayState;

	var dadbattleBlack:BGSprite;
	var dadbattleLight:BGSprite;
	var dadbattleSmokes:FlxSpriteGroup;

	// Spooky
	public var halloweenBG:BGSprite;
	public var halloweenWhite:FlxSprite;
	public var lightningStrikeBeat:Int = 0;
	public var lightningOffset:Int = 8;

	// Philly
	public var trainMoving:Bool = false;
	public var trainFrameTiming:Float = 0;
	public var trainCars:Int = 8;
	public var trainFinishing:Bool = false;
	public var trainCooldown:Int = 0;
	public var phillyGlowGradient:PhillyGlowGradient;
	public var blammedLightsBlack:FlxSprite;
	public var phillyWindowEvent:BGSprite;
	public var phillyGlowParticles:FlxTypedGroup<PhillyGlowParticle>;
	public var phillyCityLights:FlxTypedGroup<FlxSprite>;
	public var phillyTrain:BGSprite;
	public var phillyStreet:BGSprite;
	public var trainSound:FlxSound;
	public var curLight:Int = -1;
	var curLightEvent:Int = -1;
	public var phillyLightsColors:Array<FlxColor> = [0xFF31A2FD, 0xFF31FD8C, 0xFFFB33F5, 0xFFFD4531, 0xFFFBA633];
	public var phillyWindow:BGSprite;

	// Limo
	public var carTimer:FlxTimer;
	public var fastCarCanDrive:Bool = true;
	public var limoKillingState:Int = 0;
	public var limo:BGSprite;
	public var limoMetalPole:BGSprite;
	public var limoLight:BGSprite;
	public var limoCorpse:BGSprite;
	public var limoCorpseTwo:BGSprite;
	public var bgLimo:BGSprite;
	public var grpLimoParticles:FlxTypedGroup<BGSprite>;
	public var grpLimoDancers:FlxTypedGroup<BackgroundDancer>;
	public var fastCar:BGSprite;
	public var limoSpeed:Float = 0;

	// Mall
	public var heyTimer:Float = 0;
	public var upperBoppers:BGSprite;
	public var bottomBoppers:BGSprite;
	public var santa:BGSprite;

	// School
	public var bgGhouls:BGSprite;
	public var bgGirls:BackgroundGirls;

	// Tank
	public var tankX:Float = 400;
	public var tankWatchtower:BGSprite;
	public var tankGround:BGSprite;
	public var tankmanRun:FlxTypedGroup<FlxSprite>;
	public var foregroundSprites:FlxTypedGroup<BGSprite>;
	public var tankAngle:Float = FlxG.random.int(-90, 45);
	public var tankSpeed:Float = FlxG.random.float(5, 7);

	public function new(game:PlayState)
	{
		this.game = game;
	}

	public function initStage(curStage:String):Void
	{
		if (Path.formatToSongPath(PlayState.SONG.song) == 'stress')
			GameOverSubstate.characterName = 'bf-holding-gf-dead';

		switch (curStage)
		{
			case 'stage':
				var bg:BGSprite = new BGSprite('stageback', -600, -200, 0.9, 0.9);
				game.add(bg);
				var stageFront:BGSprite = new BGSprite('stagefront', -650, 600, 0.9, 0.9);
				stageFront.setGraphicSize(Std.int(stageFront.width * 1.1));
				stageFront.updateHitbox();
				game.add(stageFront);
				if (!ClientPrefs.lowQuality) {
					var stageCurtains:BGSprite = new BGSprite('stagecurtains', -500, -300, 1.3, 1.3);
					stageCurtains.setGraphicSize(Std.int(stageCurtains.width * 0.9));
					stageCurtains.updateHitbox();
					game.add(stageCurtains);
				}

			case 'spooky':
				halloweenBG = new BGSprite('halloween_bg', -200, -100, 1, 1, ['halloweem bg0', 'halloweem bg lightning strike']);
				halloweenBG.animation.play('halloweem bg0');
				game.add(halloweenBG);
				halloweenWhite = new FlxSprite(-800, -400);
				halloweenWhite.makeGraphic(Std.int(FlxG.width * 2), Std.int(FlxG.height * 2), FlxColor.WHITE);
				halloweenWhite.alpha = 0;
				halloweenWhite.blend = ADD;

			case 'philly':
				if (!ClientPrefs.lowQuality) {
					var bg:BGSprite = new BGSprite('philly/sky', -100, 0, 0.1, 0.1);
					game.add(bg);
				}
				var city:BGSprite = new BGSprite('philly/city', -10, 0, 0.3, 0.3);
				city.setGraphicSize(Std.int(city.width * 0.85)); city.updateHitbox();
				game.add(city);
				phillyWindow = new BGSprite('philly/window', city.x, city.y, 0.3, 0.3);
				phillyWindow.setGraphicSize(Std.int(phillyWindow.width * 0.85)); phillyWindow.updateHitbox();
				game.add(phillyWindow); phillyWindow.alpha = 0;
				if (!ClientPrefs.lowQuality) {
					var streetBehind:BGSprite = new BGSprite('philly/behindTrain', -40, 50);
					game.add(streetBehind);
				}
				phillyTrain = new BGSprite('philly/train', 2000, 360); game.add(phillyTrain);
				trainSound = new FlxSound().loadEmbedded(Path.sound('train_passes')); FlxG.sound.list.add(trainSound);
				phillyStreet = new BGSprite('philly/street', -40, 50); game.add(phillyStreet);

			case 'limo':
				var skyBG:BGSprite = new BGSprite('limo/limoSunset', -120, -50, 0.1, 0.1); game.add(skyBG);
				if (!ClientPrefs.lowQuality) {
					limoMetalPole = new BGSprite('gore/metalPole', -500, 220, 0.4, 0.4); game.add(limoMetalPole);
					bgLimo = new BGSprite('limo/bgLimo', -150, 480, 0.4, 0.4, ['background limo pink'], true); game.add(bgLimo);
					limoCorpse = new BGSprite('gore/noooooo', -500, limoMetalPole.y - 130, 0.4, 0.4, ['Henchmen on rail'], true); game.add(limoCorpse); limoCorpse.visible = false;
					limoCorpseTwo = new BGSprite('gore/noooooo', -500, limoMetalPole.y, 0.4, 0.4, ['henchmen death'], true); game.add(limoCorpseTwo); limoCorpseTwo.visible = false;
					grpLimoDancers = new FlxTypedGroup<BackgroundDancer>(); game.add(grpLimoDancers);
					for (i in 0...5) {
						var dancer:BackgroundDancer = new BackgroundDancer((370 * i) + 170, bgLimo.y - 400); dancer.scrollFactor.set(0.4, 0.4);
						grpLimoDancers.add(dancer);
					}
					limoLight = new BGSprite('gore/coldHeartKiller', limoMetalPole.x - 180, limoMetalPole.y - 80, 0.4, 0.4); game.add(limoLight);
					grpLimoParticles = new FlxTypedGroup<BGSprite>(); game.add(grpLimoParticles);
					var particle:BGSprite = new BGSprite('gore/stupidBlood', -400, -400, 0.4, 0.4, ['blood'], false); particle.alpha = 0.01;
					grpLimoParticles.add(particle);
				}
				limo = new BGSprite('limo/limoDrive', -120, 550, 1, 1, ['Limo stage'], true);
				fastCar = new BGSprite('limo/fastCarLol', -300, 160); fastCar.active = true;

			case 'mall':
				var bg:BGSprite = new BGSprite('christmas/bgWalls', -1000, -500, 0.2, 0.2);
				bg.setGraphicSize(Std.int(bg.width * 0.8)); bg.updateHitbox(); game.add(bg);
				if (!ClientPrefs.lowQuality) {
					upperBoppers = new BGSprite('christmas/upperBop', -240, -90, 0.33, 0.33, ['Upper Crowd Bob']);
					upperBoppers.setGraphicSize(Std.int(upperBoppers.width * 0.85)); upperBoppers.updateHitbox(); game.add(upperBoppers);
					var bgEscalator:BGSprite = new BGSprite('christmas/bgEscalator', -1100, -600, 0.3, 0.3);
					bgEscalator.setGraphicSize(Std.int(bgEscalator.width * 0.9)); bgEscalator.updateHitbox(); game.add(bgEscalator);
				}
				var tree:BGSprite = new BGSprite('christmas/christmasTree', 370, -250, 0.40, 0.40); game.add(tree);
				bottomBoppers = new BGSprite('christmas/bottomBop', -300, 140, 0.9, 0.9, ['Bottom Level Boppers Idle']);
				bottomBoppers.animation.addByPrefix('hey', 'Bottom Level Boppers HEY', 24, false);
				bottomBoppers.setGraphicSize(Std.int(bottomBoppers.width * 1)); bottomBoppers.updateHitbox(); game.add(bottomBoppers);
				var fgSnow:BGSprite = new BGSprite('christmas/fgSnow', -600, 700); game.add(fgSnow);
				santa = new BGSprite('christmas/santa', -840, 150, 1, 1, ['santa idle in fear']); game.add(santa);

			case 'mallEvil':
				var bg:BGSprite = new BGSprite('christmas/evilBG', -400, -500, 0.2, 0.2);
				bg.setGraphicSize(Std.int(bg.width * 0.8)); bg.updateHitbox(); game.add(bg);
				var evilTree:BGSprite = new BGSprite('christmas/evilTree', 300, -300, 0.2, 0.2); game.add(evilTree);
				var evilSnow:BGSprite = new BGSprite('christmas/evilSnow', -200, 700); game.add(evilSnow);

			case 'school':
				var bgSky:BGSprite = new BGSprite('weeb/weebSky', 0, 0, 0.1, 0.1); game.add(bgSky); bgSky.antialiasing = false;
				var repositionShit = -200;
				var bgSchool:BGSprite = new BGSprite('weeb/weebSchool', repositionShit, 0, 0.6, 0.90); game.add(bgSchool); bgSchool.antialiasing = false;
				var bgStreet:BGSprite = new BGSprite('weeb/weebStreet', repositionShit, 0, 0.95, 0.95); game.add(bgStreet); bgStreet.antialiasing = false;
				var widShit = Std.int(bgSky.width * 6);
				if (!ClientPrefs.lowQuality) {
					var fgTrees:BGSprite = new BGSprite('weeb/weebTreesBack', repositionShit + 170, 130, 0.9, 0.9);
					fgTrees.setGraphicSize(Std.int(widShit * 0.8)); fgTrees.updateHitbox(); game.add(fgTrees); fgTrees.antialiasing = false;
				}
				var bgTrees:FlxSprite = new FlxSprite(repositionShit - 380, -800);
				bgTrees.frames = Path.getPackerAtlas('weeb/weebTrees');
				bgTrees.animation.add('treeLoop', [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18], 12);
				bgTrees.animation.play('treeLoop'); bgTrees.scrollFactor.set(0.85, 0.85); game.add(bgTrees); bgTrees.antialiasing = false;
				if (!ClientPrefs.lowQuality) {
					var treeLeaves:BGSprite = new BGSprite('weeb/petals', repositionShit, -40, 0.85, 0.85, ['PETALS ALL'], true);
					treeLeaves.setGraphicSize(widShit); treeLeaves.updateHitbox(); game.add(treeLeaves); treeLeaves.antialiasing = false;
				}
				bgSky.setGraphicSize(widShit); bgSchool.setGraphicSize(widShit); bgStreet.setGraphicSize(widShit); bgTrees.setGraphicSize(Std.int(widShit * 1.4));
				bgSky.updateHitbox(); bgSchool.updateHitbox(); bgStreet.updateHitbox(); bgTrees.updateHitbox();
				if (!ClientPrefs.lowQuality) {
					bgGirls = new BackgroundGirls(-100, 190); bgGirls.scrollFactor.set(0.9, 0.9);
					bgGirls.setGraphicSize(Std.int(bgGirls.width * PlayState.daPixelZoom)); bgGirls.updateHitbox(); game.add(bgGirls);
				}

			case 'schoolEvil':
				var posX = 400;
				var posY = 200;
				if (!ClientPrefs.lowQuality) {
					var bg:BGSprite = new BGSprite('weeb/animatedEvilSchool', posX, posY, 0.8, 0.9, ['background 2'], true);
					bg.scale.set(6, 6);
					bg.antialiasing = false;
					game.add(bg);

					bgGhouls = new BGSprite('weeb/bgGhouls', -100, 190, 0.9, 0.9, ['BG freaks glitch instance'], false);
					bgGhouls.setGraphicSize(Std.int(bgGhouls.width * PlayState.daPixelZoom));
					bgGhouls.updateHitbox();
					bgGhouls.visible = false;
					bgGhouls.antialiasing = false;
					bgGhouls.animation.finishCallback = function(name:String) {
						bgGhouls.visible = false;
					};
					game.add(bgGhouls);
				} else {
					var bg:BGSprite = new BGSprite('weeb/animatedEvilSchool_low', posX, posY, 0.8, 0.9);
					bg.scale.set(6, 6);
					bg.antialiasing = false;
					game.add(bg);
				}

			case 'tank':
				var sky:BGSprite = new BGSprite('tankSky', -400, -400, 0, 0); game.add(sky);
				if (!ClientPrefs.lowQuality) {
					var clouds:BGSprite = new BGSprite('tankClouds', FlxG.random.int(-700, -100), FlxG.random.int(-20, 20), 0.1, 0.1);
					clouds.active = true; clouds.velocity.x = FlxG.random.float(5, 15); game.add(clouds);
					var mountains:BGSprite = new BGSprite('tankMountains', -300, -20, 0.2, 0.2);
					mountains.setGraphicSize(Std.int(1.2 * mountains.width)); mountains.updateHitbox(); game.add(mountains);
					var buildings:BGSprite = new BGSprite('tankBuildings', -200, 0, 0.3, 0.3);
					buildings.setGraphicSize(Std.int(1.1 * buildings.width)); buildings.updateHitbox(); game.add(buildings);
				}
				var ruins:BGSprite = new BGSprite('tankRuins', -200, 0, .35, .35);
				ruins.setGraphicSize(Std.int(1.1 * ruins.width)); ruins.updateHitbox(); game.add(ruins);
				if (!ClientPrefs.lowQuality) {
					var smokeLeft:BGSprite = new BGSprite('smokeLeft', -200, -100, 0.4, 0.4, ['SmokeBlurLeft'], true); game.add(smokeLeft);
					var smokeRight:BGSprite = new BGSprite('smokeRight', 1100, -100, 0.4, 0.4, ['SmokeRight'], true); game.add(smokeRight);
					tankWatchtower = new BGSprite('tankWatchtower', 100, 50, 0.5, 0.5, ['watchtower gradient color']); game.add(tankWatchtower);
				}
				tankGround = new BGSprite('tankRolling', 300, 300, 0.5, 0.5, ['BG tank w lighting'], true); game.add(tankGround);
				moveTank();

				// The ridge masks the runners' legs, but the rolling tank stays behind them.
				tankmanRun = new FlxTypedGroup<FlxSprite>();
				game.add(tankmanRun);

				var tankGroundReal:BGSprite = new BGSprite('tankGround', -420, -150);
				tankGroundReal.setGraphicSize(Std.int(1.15 * tankGroundReal.width)); tankGroundReal.updateHitbox(); game.add(tankGroundReal);

				foregroundSprites = new FlxTypedGroup<BGSprite>();
				var tank0 = new BGSprite('tank0', -500, 650, 1.7, 1.5, ['fg']); foregroundSprites.add(tank0);
				if (!ClientPrefs.lowQuality) {
					var tank1 = new BGSprite('tank1', -300, 750, 2, 0.2, ['fg']); foregroundSprites.add(tank1);
					var tank2 = new BGSprite('tank2', 450, 940, 1.5, 1.5, ['foreground']); foregroundSprites.add(tank2);
					var tank4 = new BGSprite('tank4', 1300, 900, 1.5, 1.5, ['fg']); foregroundSprites.add(tank4);
					var tank5 = new BGSprite('tank5', 1620, 700, 1.5, 1.5, ['fg']); foregroundSprites.add(tank5);
					var tank3 = new BGSprite('tank3', 1300, 1200, 3.5, 2.5, ['fg']); foregroundSprites.add(tank3);
				}
		}
	}

	public function update(elapsed:Float):Void
	{
		if (heyTimer > 0) heyTimer = Math.max(0, heyTimer - elapsed * game.playbackRate);
		if (tankGround != null) moveTank(elapsed);
	}

	public function addBehindCharacters():Void
	{
		if (limo != null) game.add(limo);
	}

	public function addForeground():Void
	{
		if (halloweenWhite != null) game.add(halloweenWhite);
		if (foregroundSprites != null) game.add(foregroundSprites);
	}

	public function onCharactersCreated():Void
	{
		switch (PlayState.curStage)
		{
			case 'limo':
				resetFastCar();
				game.addBehindGF(fastCar);
			case 'schoolEvil':
				game.addBehindDad(new FlxTrail(game.dad, null, 4, 24, 0.3, 0.069));
		}
	}

	public function setPaused(paused:Bool):Void
	{
		if (carTimer != null) carTimer.active = !paused;
	}

	public function onCountdownTick():Void
	{
		if (bottomBoppers != null) danceMall(true);
	}

	function danceMall(countdown:Bool):Void
	{
		if (upperBoppers != null) upperBoppers.dance(true);
		if (countdown || heyTimer <= 0) bottomBoppers.dance(true);
		santa.dance(true);
	}

	public function beatHit(curStage:String, curBeat:Int):Void
	{
		switch (curStage)
		{
			case 'tank':
				if (tankWatchtower != null)
					tankWatchtower.dance();
				foregroundSprites.forEach(function(spr:BGSprite)
				{
					spr.dance();
				});

			case 'school':
				if (bgGirls != null) bgGirls.dance();

			case 'mall':
				danceMall(false);

			case 'limo':
				if (grpLimoDancers != null)
				{
					grpLimoDancers.forEach(function(dancer:BackgroundDancer)
					{
						dancer.dance();
					});
				}

				if (FlxG.random.bool(10) && fastCarCanDrive)
					fastCarDrive();

			case 'philly':
				if (!trainMoving)
					trainCooldown += 1;

				if (curBeat % 4 == 0)
				{
					curLight = FlxG.random.int(0, phillyLightsColors.length - 1, [curLight]);
					phillyWindow.color = phillyLightsColors[curLight];
					phillyWindow.alpha = 1;
				}

				if (curBeat % 8 == 4 && FlxG.random.bool(30) && !trainMoving && trainCooldown > 8)
				{
					trainCooldown = FlxG.random.int(-4, 0);
					trainStart();
				}
			case 'spooky':
				if (FlxG.random.bool(10) && curBeat > lightningStrikeBeat + lightningOffset)
					lightningStrikeShit();
		}
	}

	public function resetFastCar():Void
	{
		fastCar.x = -12600;
		fastCar.y = FlxG.random.int(140, 250);
		fastCar.velocity.x = 0;
		fastCarCanDrive = true;
	}

	public function fastCarDrive()
	{
		// trace('Car drive');
		FlxG.sound.play(Path.soundRandom('carPass', 0, 1), 0.7);

		fastCar.velocity.x = (FlxG.random.int(170, 220) / FlxG.elapsed) * 3;
		fastCarCanDrive = false;
		carTimer = new FlxTimer().start(2, function(tmr:FlxTimer)
		{
			resetFastCar();
			carTimer = null;
		});
	}

	public function trainStart():Void
	{
		trainMoving = true;
		if (!trainSound.playing)
			trainSound.play(true);
	}

	var startedMoving:Bool = false;

	function updateTrainPos():Void
	{
		if (trainSound.time >= 4700)
		{
			startedMoving = true;
			if (game.gf != null)
			{
				game.gf.playAnim('hairBlow');
				game.gf.specialAnim = true;
			}
		}

		if (startedMoving)
		{
			phillyTrain.x -= 400;

			if (phillyTrain.x < -2000 && !trainFinishing)
			{
				phillyTrain.x = -1150;
				trainCars -= 1;

				if (trainCars <= 0)
					trainFinishing = true;
			}

			if (phillyTrain.x < -4000 && trainFinishing)
				trainReset();
		}
	}

	function trainReset():Void
	{
		if (game.gf != null)
		{
			game.gf.danced = false; // Sets head to the correct position once the animation ends
			game.gf.playAnim('hairFall');
			game.gf.specialAnim = true;
		}
		phillyTrain.x = FlxG.width + 200;
		trainMoving = false;
		// trainSound.stop();
		// trainSound.time = 0;
		trainCars = 8;
		trainFinishing = false;
		startedMoving = false;
	}

	public function lightningStrikeShit():Void
	{
		FlxG.sound.play(Path.soundRandom('thunder_', 1, 2));
		if (!ClientPrefs.lowQuality)
			halloweenBG.animation.play('halloweem bg lightning strike');

		lightningStrikeBeat = game.getCurBeat();
		lightningOffset = FlxG.random.int(8, 24);

		if (game.boyfriend.animOffsets.exists('scared'))
		{
			game.boyfriend.playAnim('scared', true);
		}

		if (game.gf != null && game.gf.animOffsets.exists('scared'))
		{
			game.gf.playAnim('scared', true);
		}

		if (ClientPrefs.camZooms)
		{
			FlxG.camera.zoom += 0.015;
			game.camHUD.zoom += 0.03;

			if (!game.camZooming)
			{ // Just a way for preventing it to be permanently zoomed until Skid & Pump hits a note
				FlxTween.tween(FlxG.camera, {zoom: game.defaultCamZoom}, 0.5);
				FlxTween.tween(game.camHUD, {zoom: 1}, 0.5);
			}
		}

		if (ClientPrefs.flashing)
		{
			halloweenWhite.alpha = 0.4;
			FlxTween.tween(halloweenWhite, {alpha: 0.5}, 0.075);
			FlxTween.tween(halloweenWhite, {alpha: 0}, 0.25, {startDelay: 0.15});
		}
	}

	public function killHenchmen():Void
	{
		if (!ClientPrefs.lowQuality && ClientPrefs.violence && PlayState.curStage == 'limo')
		{
			if (limoKillingState < 1)
			{
				limoMetalPole.x = -400;
				limoMetalPole.visible = true;
				limoLight.visible = true;
				limoCorpse.visible = false;
				limoCorpseTwo.visible = false;
				limoKillingState = 1;

				#if ACHIEVEMENTS_ALLOWED
				Achievements.henchmenDeath++;
				FlxG.save.data.henchmenDeath = Achievements.henchmenDeath;
				var achieve:String = game.checkForAchievement(['roadkill_enthusiast']);
				if (achieve != null)
				{
					game.startAchievement(achieve);
				}
				else
				{
					FlxG.save.flush();
				}
				FlxG.log.add('Deaths: ' + Achievements.henchmenDeath);
				#end
			}
		}
	}

	function resetLimoKill():Void
	{
		if (PlayState.curStage == 'limo')
		{
			limoMetalPole.x = -500;
			limoMetalPole.visible = false;
			limoLight.x = -500;
			limoLight.visible = false;
			limoCorpse.x = -500;
			limoCorpse.visible = false;
			limoCorpseTwo.x = -500;
			limoCorpseTwo.visible = false;
		}
	}

	function moveTank(?elapsed:Float = 0):Void
	{
		if (!game.inCutscene)
		{
			tankAngle += elapsed * tankSpeed;
			tankGround.angle = tankAngle - 75;
			tankGround.x = tankX + 1500 * Math.cos(Math.PI / 180 * (tankAngle + 180));
			tankGround.y = 1300 + 1100 * Math.sin(Math.PI / 180 * (tankAngle + 180));
		}
	}

	public function schoolIntro(?dialogueBox:DialogueBox):Void
	{
		game.inCutscene = true;
		var black:FlxSprite = new FlxSprite(-100, -100).makeGraphic(FlxG.width * 2, FlxG.height * 2, FlxColor.BLACK);
		black.scrollFactor.set();
		game.add(black);

		var red:FlxSprite = new FlxSprite(-100, -100).makeGraphic(FlxG.width * 2, FlxG.height * 2, 0xFFff1b31);
		red.scrollFactor.set();

		var senpaiEvil:FlxSprite = new FlxSprite();
		senpaiEvil.frames = Path.getSparrowAtlas('weeb/senpaiCrazy');
		senpaiEvil.animation.addByPrefix('idle', 'Senpai Pre Explosion', 24, false);
		senpaiEvil.setGraphicSize(Std.int(senpaiEvil.width * 6));
		senpaiEvil.scrollFactor.set();
		senpaiEvil.updateHitbox();
		senpaiEvil.screenCenter();
		senpaiEvil.x += 300;

		var songName:String = Path.formatToSongPath(PlayState.SONG.song);
		if (songName == 'roses' || songName == 'thorns')
		{
			game.remove(black);

			if (songName == 'thorns')
			{
				game.add(red);
				game.camHUD.visible = false;
			}
		}

		new FlxTimer().start(0.3, function(tmr:FlxTimer)
		{
			black.alpha -= 0.15;

			if (black.alpha > 0)
			{
				tmr.reset(0.3);
			}
			else
			{
				if (dialogueBox != null)
				{
					if (Path.formatToSongPath(PlayState.SONG.song) == 'thorns')
					{
						game.add(senpaiEvil);
						senpaiEvil.alpha = 0;
						new FlxTimer().start(0.3, function(swagTimer:FlxTimer)
						{
							senpaiEvil.alpha += 0.15;
							if (senpaiEvil.alpha < 1)
							{
								swagTimer.reset();
							}
							else
							{
								senpaiEvil.animation.play('idle');
								FlxG.sound.play(Path.sound('Senpai_Dies'), 1, false, null, true, function()
								{
									game.remove(senpaiEvil);
									game.remove(red);
									FlxG.camera.fade(FlxColor.WHITE, 0.01, true, function()
									{
										game.add(dialogueBox);
										game.camHUD.visible = true;
									}, true);
								});
								new FlxTimer().start(3.2, function(deadTime:FlxTimer)
								{
									FlxG.camera.fade(FlxColor.WHITE, 1.6, false);
								});
							}
						});
					}
					else
					{
						game.add(dialogueBox);
					}
				}
				else
					game.startCountdown();

				game.remove(black);
			}
		});
	}

	public function tankIntro():Void
	{
		var song = Path.formatToSongPath(PlayState.SONG.song);
		var frames = Path.getSparrowAtlas('cutscenes/' + song);
		if (frames == null || (song == 'stress' && (game.gf == null || foregroundSprites == null)))
		{
			game.startCountdown();
			return;
		}

		var scene = new CutsceneHandler();
		var tankman = new FlxSprite(game.dad.x, game.dad.y);
		tankman.frames = frames;
		tankman.antialiasing = ClientPrefs.globalAntialiasing;
		game.addBehindDad(tankman);
		scene.push(tankman);

		var dadVisible = game.dadGroup.visible;
		var hudVisible = game.camHUD.visible;
		var wasZooming = game.camZooming;
		var bfFinish = game.boyfriend.animation.finishCallback;
		game.dadGroup.visible = false;
		game.camHUD.visible = false;
		game.inCutscene = true;
		game.camZooming = false;
		game.snapCamFollowToPos(game.dad.x + 280, game.dad.y + 170);

		scene.finishCallback = function()
		{
			var duration = Conductor.crochet / 1000 * 4.5;
			if (scene.music != null && FlxG.sound.music != null)
				FlxG.sound.music.fadeOut(duration);
			FlxTween.tween(FlxG.camera, {zoom: game.defaultCamZoom}, duration, {ease: FlxEase.quadInOut});

			game.dadGroup.visible = dadVisible;
			game.camHUD.visible = hudVisible;
			game.boyfriend.animation.finishCallback = bfFinish;
			if (game.gf != null) game.gf.dance();
			game.camZooming = wasZooming;
			game.inCutscene = false;
			game.moveCamera(true);
			game.startCountdown();
		};

		// Align the boots in each trimmed atlas with Tankman's gameplay idle.
		switch (song)
		{
			case 'ugh':
				scene.endTime = 12;
				scene.music = 'DISTORTO';
				tankman.offset.set(0, 4);
				tankman.animation.addByPrefix('wellWell', 'TANK TALK 1 P1', 24, false);
				tankman.animation.addByPrefix('killYou', 'TANK TALK 1 P2', 24, false);
				tankman.animation.play('wellWell');
				scene.syncAnimation(tankman, 0.1);
				FlxG.camera.zoom = game.defaultCamZoom * 1.2;
				var well = Path.sound('wellWellWell');
				var beep = Path.sound('bfBeep');
				var kill = Path.sound('killYou');
				scene.timer(0.1, function() scene.playVoice(well, 0.1));
				scene.timer(3, function()
				{
					FlxTween.tween(game.camFollowPos, {x: game.boyfriend.x + 240, y: game.boyfriend.y + 160}, 1, {ease: FlxEase.quadInOut});
				});
				scene.timer(4.5, function()
				{
					game.boyfriend.playAnim('singUP', true);
					game.boyfriend.specialAnim = true;
					scene.playVoice(beep, 4.5);
					scene.syncAnimation(game.boyfriend, 4.5);
				});
				scene.timer(6, function()
				{
					FlxTween.tween(game.camFollowPos, {x: game.dad.x + 280, y: game.dad.y + 170}, 1, {ease: FlxEase.quadInOut});
					tankman.offset.set(38, 13);
					tankman.animation.play('killYou', true);
					scene.playVoice(kill, 6);
					scene.syncAnimation(tankman, 6);
				});

			case 'guns':
				scene.endTime = 11.5;
				scene.music = 'DISTORTO';
				tankman.offset.set(0, 7);
				tankman.animation.addByPrefix('tightBars', 'TANK TALK 2', 24, false);
				tankman.animation.play('tightBars');
				scene.syncAnimation(tankman, 0);
				game.boyfriend.animation.curAnim.finish();
				var speech = Path.sound('tankSong2');
				scene.onStart = function()
				{
					scene.playVoice(speech);
					FlxTween.tween(FlxG.camera, {zoom: game.defaultCamZoom * 1.2}, 4, {ease: FlxEase.quadInOut});
				};
				scene.timer(4, function()
				{
					FlxTween.tween(FlxG.camera, {zoom: game.defaultCamZoom * 1.44}, 0.5, {ease: FlxEase.quadInOut});
					if (game.gf == null || game.gf.animation.getByName('sad') == null) return;
					game.gf.playAnim('sad', true);
					scene.syncAnimation(game.gf, 4, true);
				});
				scene.timer(4.5, function()
				{
					FlxTween.tween(FlxG.camera, {zoom: game.defaultCamZoom * 1.2}, 1, {ease: FlxEase.quadInOut});
				});

			case 'stress':
				stressIntro(scene, tankman);
		}
	}

	function stressIntro(scene:CutsceneHandler, tankman:FlxSprite):Void
	{
		scene.endTime = 35.5;
		var gf = game.gf;
		var bf = game.boyfriend;
		var gfVisible = game.gfGroup.visible;
		var bfVisible = game.boyfriendGroup.visible;
		game.gfGroup.visible = false;
		game.boyfriendGroup.visible = false;
		game.snapCamFollowToPos(game.dad.x + 400, game.dad.y + 170);
		foregroundSprites.forEach(function(spr) spr.y += 100);

		tankman.offset.set(94, 34);
		tankman.animation.addByPrefix('part1', 'TANK TALK 3 P1 UNCUT', 24, false);
		tankman.animation.play('part1');
		scene.syncAnimation(tankman, 0);

		var tankman2 = new FlxSprite(game.dad.x, game.dad.y);
		tankman2.frames = Path.getSparrowAtlas('cutscenes/stress2');
		tankman2.antialiasing = ClientPrefs.globalAntialiasing;
		tankman2.offset.set(4, 28);
		tankman2.animation.addByPrefix('part2', 'TANK TALK 3 P2 UNCUT', 24, false);
		tankman2.visible = false;
		game.addBehindDad(tankman2);
		scene.push(tankman2);

		// In Stress the GF slot is Pico. Keep the speaker cabinet fixed through every swap.
		function speakerSprite(dx:Float, dy:Float):FlxSprite
		{
			var spr = new FlxSprite(gf.x + dx, gf.y + dy);
			spr.scrollFactor.copyFrom(gf.scrollFactor);
			spr.antialiasing = ClientPrefs.globalAntialiasing;
			game.addBehindGF(spr);
			scene.push(spr);
			return spr;
		}

		var dance:FlxSprite = null;
		if (!ClientPrefs.lowQuality)
		{
			dance = speakerSprite(-110, 143);
			dance.frames = Path.getSparrowAtlas('characters/gfTankmen');
			dance.animation.addByPrefix('dance', 'GF Dancing at Gunpoint', 24, true);
			dance.animation.play('dance');
			scene.syncAnimation(dance, 0);
		}

		var turn = speakerSprite(-107, 125);
		turn.frames = Path.getSparrowAtlas('cutscenes/stressGF');
		turn.animation.addByPrefix('turn', 'GF STARTS TO TURN PART 1', 24, false);
		turn.animation.addByPrefix('rescue', 'GF STARTS TO TURN PART 2', 24, false);
		turn.animation.play('turn');
		var turnStart = 15.2;
		var rescueStart = turnStart + turn.animation.getByName('turn').numFrames / 24;
		var catchStart = rescueStart + turn.animation.getByName('rescue').numFrames / 24;
		scene.syncAnimation(turn, turnStart);
		turn.visible = dance == null;

		var pico = speakerSprite(-849, -264);
		pico.frames = AtlasFrameMaker.construct('cutscenes/stressPico', ['Pico Badass']);
		pico.animation.addByPrefix('rescue', 'Pico Badass', 24, false);
		pico.visible = false;

		// BF's solo idle is 20 px shorter than the idle where he is holding GF.
		var solo = new FlxSprite(bf.x + 5, bf.y + 20);
		solo.frames = Path.getSparrowAtlas('characters/BOYFRIEND');
		solo.antialiasing = ClientPrefs.globalAntialiasing;
		solo.animation.addByPrefix('idle', 'BF idle dance', 24, false);
		solo.animation.play('idle');
		solo.animation.curAnim.finish();
		game.addBehindBF(solo);
		scene.push(solo);

		function playAndHoldIdle(anim:String, start:Float):Void
		{
			bf.playAnim(anim, true);
			scene.syncAnimation(bf, start);
			bf.animation.finishCallback = function(name)
			{
				if (name != anim) return;
				bf.animation.finishCallback = null;
				bf.playAnim('idle', true);
				bf.animation.curAnim.finish();
			};
		}

		// Schedule both swaps on the soundtrack so a slow frame can't delay the next clip.
		scene.timer(rescueStart, function()
		{
			turn.offset.set(224, 445);
			turn.animation.play('rescue', true);
			scene.syncAnimation(turn, rescueStart);
		});
		scene.timer(catchStart, function()
		{
			turn.visible = false;
			pico.visible = true;
			pico.animation.play('rescue', true);
			scene.syncAnimation(pico, catchStart);
			game.boyfriendGroup.visible = bfVisible;
			solo.visible = false;
			playAndHoldIdle('bfCatch', catchStart);
		});
		pico.animation.finishCallback = function(name)
		{
			pico.visible = false;
			game.gfGroup.visible = gfVisible;
		};

		var speech = Path.sound('stressCutscene');
		scene.onStart = function()
		{
			scene.playVoice(speech);
			FlxTween.tween(FlxG.camera, {zoom: game.defaultCamZoom * 1.2}, 1, {ease: FlxEase.quadInOut});
		};
		scene.timer(turnStart, function()
		{
			FlxTween.tween(game.camFollowPos, {x: gf.x + 330, y: gf.y + 360}, 1, {ease: FlxEase.sineOut});
			FlxTween.tween(FlxG.camera, {zoom: game.defaultCamZoom * 1.44}, 2.25, {ease: FlxEase.quadInOut});
			if (dance != null) dance.visible = false;
			turn.visible = true;
		});

		function zoomBack():Void
		{
			game.snapCamFollowToPos(game.dad.x + 610, game.dad.y + 85);
			FlxG.camera.zoom = game.defaultCamZoom - 0.1;
		}

		scene.timer(17.5, zoomBack);
		scene.timer(19.5, function()
		{
			tankman2.animation.play('part2', true);
			scene.syncAnimation(tankman2, 19.5);
			tankman2.visible = true;
			tankman.visible = false;
		});
		scene.timer(20, function() game.snapCamFollowToPos(game.dad.x + 500, game.dad.y + 170));
		scene.timer(31.2, function()
		{
			playAndHoldIdle('singUPmiss', 31.2);
			game.snapCamFollowToPos(bf.x + 280, bf.y + 200);
			FlxTween.tween(FlxG.camera, {zoom: game.defaultCamZoom * 1.44}, 0.25, {ease: FlxEase.elasticOut});
		});
		scene.timer(32.2, function()
		{
			zoomBack();
			foregroundSprites.forEach(function(spr) spr.y -= 100);
		});
		scene.finishCallback2 = function()
		{
			game.gfGroup.visible = gfVisible;
			game.boyfriendGroup.visible = bfVisible;
		};
	}

	public function checkCutscene(daSong:String, onNext:Void->Void, onSkip:Void->Void):Bool
	{
		switch (daSong)
		{
			case "monster":
				var whiteScreen:FlxSprite = new FlxSprite(0, 0).makeGraphic(Std.int(FlxG.width * 2), Std.int(FlxG.height * 2), FlxColor.WHITE);
				game.add(whiteScreen);
				whiteScreen.scrollFactor.set();
				whiteScreen.blend = ADD;
				game.camHUD.visible = false;
				game.snapCamFollowToPos(game.dad.getMidpoint().x + 150, game.dad.getMidpoint().y - 100);
				game.inCutscene = true;

				FlxTween.tween(whiteScreen, {alpha: 0}, 1, {
					startDelay: 0.1,
					ease: FlxEase.linear,
					onComplete: function(twn:FlxTween)
					{
						game.camHUD.visible = true;
						game.remove(whiteScreen);
						game.startCountdown();
					}
				});
				FlxG.sound.play(Path.soundRandom('thunder_', 1, 2));
				if (game.gf != null)
					game.gf.playAnim('scared', true);
				game.boyfriend.playAnim('scared', true);

			case "winter-horrorland":
				var blackScreen:FlxSprite = new FlxSprite().makeGraphic(Std.int(FlxG.width * 2), Std.int(FlxG.height * 2), FlxColor.BLACK);
				game.add(blackScreen);
				blackScreen.scrollFactor.set();
				game.camHUD.visible = false;
				game.inCutscene = true;

				FlxTween.tween(blackScreen, {alpha: 0}, 0.7, {
					ease: FlxEase.linear,
					onComplete: function(twn:FlxTween)
					{
						game.remove(blackScreen);
					}
				});
				FlxG.sound.play(Path.sound('Lights_Turn_On'));
				game.snapCamFollowToPos(400, -2050);
				FlxG.camera.focusOn(game.camFollow);
				FlxG.camera.zoom = 1.5;

				new FlxTimer().start(0.8, function(tmr:FlxTimer)
				{
					game.camHUD.visible = true;
					game.remove(blackScreen);
					FlxTween.tween(FlxG.camera, {zoom: game.defaultCamZoom}, 2.5, {
						ease: FlxEase.quadInOut,
						onComplete: function(twn:FlxTween)
						{
							game.startCountdown();
						}
					});
				});
			case 'senpai' | 'roses' | 'thorns':
				var lines = FileUtil.readLines(Path.txt(daSong + '/' + daSong + 'Dialogue'));
				if (lines.length == 0) return false;
				var dialogueBox = new DialogueBox(false, lines);
				dialogueBox.scrollFactor.set();
				dialogueBox.cameras = [game.camHUD];
				dialogueBox.finishThing = game.startCountdown;
				dialogueBox.nextDialogueThing = onNext;
				dialogueBox.skipDialogueThing = onSkip;
				if (daSong == 'roses')
					FlxG.sound.play(Path.sound('ANGRY'));
				schoolIntro(dialogueBox);

			case 'ugh' | 'guns' | 'stress':
				tankIntro();

			default:
				return false;
		}
		return true;
	}

	public static function defaultSong():SwagSong
	{
		return Song.loadFromJson('tutorial', 'tutorial');
	}

	public function gameOverVoice():openfl.media.Sound
	{
		return PlayState.curStage == 'tank' ? Path.soundRandom('jeffGameover/jeffGameover-', 1, 25) : null;
	}

	var cameraTwn:FlxTween;

	public function allowsOpponentZoom():Bool
	{
		return Path.formatToSongPath(PlayState.SONG.song) != 'tutorial';
	}

	public function onCameraMove(zoomIn:Bool):Void
	{
		var zoom = zoomIn ? 1.3 : 1.0;
		if (cameraTwn != null || FlxG.camera.zoom == zoom || allowsOpponentZoom()) return;
		cameraTwn = FlxTween.tween(FlxG.camera, {zoom: zoom}, Conductor.stepCrochet * 4 / 1000, {
			ease: FlxEase.elasticInOut,
			onComplete: function(_) cameraTwn = null
		});
	}

	public function beforeNextSong():Float
	{
		if (Path.formatToSongPath(PlayState.SONG.song) != 'eggnog') return 0;
		var blackout = new FlxSprite(-FlxG.width * FlxG.camera.zoom, -FlxG.height * FlxG.camera.zoom);
		blackout.makeGraphic(FlxG.width * 3, FlxG.height * 3, FlxColor.BLACK);
		blackout.scrollFactor.set();
		game.add(blackout);
		game.camHUD.visible = false;
		FlxG.sound.play(Path.sound('Lights_Shut_off'));
		return 1.5;
	}

	public static function resolveStage(songName:String, stage:String):String
	{
		if (stage != null && stage.length > 0) return stage;
		return switch (songName == null ? '' : Path.formatToSongPath(songName))
		{
			case 'spookeez' | 'south' | 'monster': 'spooky';
			case 'pico' | 'blammed' | 'philly' | 'philly-nice': 'philly';
			case 'milf' | 'satin-panties' | 'high': 'limo';
			case 'cocoa' | 'eggnog': 'mall';
			case 'winter-horrorland': 'mallEvil';
			case 'senpai' | 'roses': 'school';
			case 'thorns': 'schoolEvil';
			case 'ugh' | 'guns' | 'stress': 'tank';
			default: 'stage';
		}
	}

	public function setVanillaGFVersion(curStage:String, songName:String, gfVersion:String):String
	{
		if (gfVersion == null || gfVersion.length < 1)
		{
			switch (curStage)
			{
				case 'limo':
					gfVersion = 'gf-car';
				case 'mall' | 'mallEvil':
					gfVersion = 'gf-christmas';
				case 'school' | 'schoolEvil':
					gfVersion = 'gf-pixel';
				case 'tank':
					gfVersion = 'gf-tankmen';
				default:
					gfVersion = 'gf';
			}

			switch (Path.formatToSongPath(songName))
			{
				case 'stress':
					gfVersion = 'pico-speaker';
			}
		}
		return gfVersion;
	}

	public static function setupCharacter(character:Character):Void
	{
		if (character.curCharacter != 'pico-speaker') return;

		character.skipDance = true;
		var notes = character.animationNotes;
		var chart = Song.loadFromJson('picospeaker', Path.formatToSongPath(PlayState.SONG.song));
		for (section in chart.notes)
			for (note in section.sectionNotes)
				notes.push(note);

		notes.sort(function(a, b) return FlxSort.byValues(FlxSort.ASCENDING, a[0], b[0]));
		TankmenBG.animationNotes = notes;
		character.playAnim('shoot1');
	}

	public static function updateCharacter(character:Character):Void
	{
		if (character.curCharacter != 'pico-speaker') return;

		var notes = character.animationNotes;
		if (notes.length > 0 && Conductor.chartPosition > notes[0][0])
		{
			var shot = (notes.shift()[1] > 2 ? 3 : 1) + FlxG.random.int(0, 1);
			character.playAnim('shoot' + shot, true);
		}
		var anim = character.animation.curAnim;
		if (anim.finished) character.playAnim(anim.name, false, false, anim.frames.length - 3);
	}

	public function setupGF(gfVersion:String):Void
	{
		if (gfVersion != 'pico-speaker' || tankmanRun == null || ClientPrefs.lowQuality) return;

		var firstTank = new TankmenBG(20, 500, true);
		firstTank.resetShit(20, 600, true);
		firstTank.strumTime = 10;
		tankmanRun.add(firstTank);

		for (note in TankmenBG.animationNotes)
		{
			if (!FlxG.random.bool(16)) continue;
			var soldier:TankmenBG = cast tankmanRun.recycle(TankmenBG);
			soldier.strumTime = note[0];
			soldier.resetShit(500, 200 + FlxG.random.int(50, 100), note[1] < 2);
			tankmanRun.add(soldier);
		}
	}

	public function eventEarlyTrigger(name:String):Float
	{
		return name == 'Kill Henchmen' ? 280 : 0;
	}

	public function prepareEvent(name:String):Void
	{
		switch (name)
		{
			case 'Dadbattle Spotlight':
				if (dadbattleBlack != null) return;
				dadbattleBlack = new BGSprite(null, -800, -400, 0, 0);
				dadbattleBlack.makeGraphic(Std.int(FlxG.width * 2), Std.int(FlxG.height * 2), FlxColor.BLACK);
				dadbattleBlack.alpha = 0.25;
				dadbattleBlack.visible = false;
				game.add(dadbattleBlack);

				dadbattleLight = new BGSprite('spotlight', 400, -400);
				dadbattleLight.alpha = 0.375;
				dadbattleLight.blend = ADD;
				dadbattleLight.visible = false;

				dadbattleSmokes = new FlxSpriteGroup();
				dadbattleSmokes.alpha = 0.7;
				dadbattleSmokes.blend = ADD;
				dadbattleSmokes.visible = false;
				game.add(dadbattleLight);
				game.add(dadbattleSmokes);

				var offsetX = 200;
				var smoke:BGSprite = new BGSprite('smoke', -1550 + offsetX, 660 + FlxG.random.float(-20, 20), 1.2, 1.05);
				smoke.setGraphicSize(Std.int(smoke.width * FlxG.random.float(1.1, 1.22)));
				smoke.updateHitbox();
				smoke.velocity.x = FlxG.random.float(15, 22);
				smoke.active = true;
				dadbattleSmokes.add(smoke);
				var smoke:BGSprite = new BGSprite('smoke', 1550 + offsetX, 660 + FlxG.random.float(-20, 20), 1.2, 1.05);
				smoke.setGraphicSize(Std.int(smoke.width * FlxG.random.float(1.1, 1.22)));
				smoke.updateHitbox();
				smoke.velocity.x = FlxG.random.float(-15, -22);
				smoke.active = true;
				smoke.flipX = true;
				dadbattleSmokes.add(smoke);

			case 'Philly Glow':
				if (phillyStreet == null || phillyGlowGradient != null) return;
				blammedLightsBlack = new FlxSprite(FlxG.width * -0.5,
					FlxG.height * -0.5).makeGraphic(Std.int(FlxG.width * 2), Std.int(FlxG.height * 2), FlxColor.BLACK);
				blammedLightsBlack.visible = false;
				game.insert(game.members.indexOf(phillyStreet), blammedLightsBlack);

				phillyWindowEvent = new BGSprite('philly/window', phillyWindow.x, phillyWindow.y, 0.3, 0.3);
				phillyWindowEvent.setGraphicSize(Std.int(phillyWindowEvent.width * 0.85));
				phillyWindowEvent.updateHitbox();
				phillyWindowEvent.visible = false;
				game.insert(game.members.indexOf(blammedLightsBlack) + 1, phillyWindowEvent);

				phillyGlowGradient = new PhillyGlowGradient(-400, 225);
				phillyGlowGradient.visible = false;
				game.insert(game.members.indexOf(blammedLightsBlack) + 1, phillyGlowGradient);
				if (!ClientPrefs.flashing)
					phillyGlowGradient.intendedAlpha = 0.7;

				game.precacheList.set('philly/particle', 'image'); // precache particle image
				phillyGlowParticles = new FlxTypedGroup<PhillyGlowParticle>();
				phillyGlowParticles.visible = false;
				game.insert(game.members.indexOf(phillyGlowGradient) + 1, phillyGlowParticles);
		}
	}

	function dadbattleSpotlight(value1:String):Void
	{
		if (dadbattleBlack == null) prepareEvent('Dadbattle Spotlight');
		var val:Null<Int> = Std.parseInt(value1);
		if (val == null)
			val = 0;

		switch (val)
		{
			case 1, 2, 3: // enable and target dad
				if (val == 1 && !dadbattleBlack.visible)
				{
					dadbattleBlack.visible = true;
					dadbattleLight.visible = true;
					FlxTween.cancelTweensOf(dadbattleSmokes);
					dadbattleSmokes.alpha = 0.7;
					dadbattleSmokes.visible = true;
					game.defaultCamZoom += 0.12;
				}

				var who:Character = game.dad;
				if (val > 2)
					who = game.boyfriend;
				// 2 only targets dad
				dadbattleLight.alpha = 0;
				new FlxTimer().start(0.12, function(tmr:FlxTimer)
				{
					dadbattleLight.alpha = 0.375;
				});
				dadbattleLight.setPosition(who.getGraphicMidpoint().x - dadbattleLight.width / 2, who.y + who.height - dadbattleLight.height + 50);

			default:
				if (!dadbattleBlack.visible) return;
				dadbattleBlack.visible = false;
				dadbattleLight.visible = false;
				game.defaultCamZoom -= 0.12;
				FlxTween.tween(dadbattleSmokes, {alpha: 0}, 1, {
					onComplete: function(twn:FlxTween)
					{
						dadbattleSmokes.visible = false;
					}
				});
		}
	}

	function phillyGlow(value1:String):Void
	{
		if (phillyGlowGradient == null) prepareEvent('Philly Glow');
		if (phillyGlowGradient == null) return;
		var lightId:Int = Std.parseInt(value1);
		if (Math.isNaN(lightId))
			lightId = 0;

		var doFlash:Void->Void = function()
		{
			var color:FlxColor = FlxColor.WHITE;
			if (!ClientPrefs.flashing)
				color.alphaFloat = 0.5;

			FlxG.camera.flash(color, 0.15, null, true);
		};

		var chars:Array<Character> = [game.boyfriend, game.dad];
		if (game.gf != null) chars.push(game.gf);
		switch (lightId)
		{
			case 0:
				if (phillyGlowGradient.visible)
				{
					doFlash();
					if (ClientPrefs.camZooms)
					{
						FlxG.camera.zoom += 0.5;
						game.camHUD.zoom += 0.1;
					}

					blammedLightsBlack.visible = false;
					phillyWindowEvent.visible = false;
					phillyGlowGradient.visible = false;
					phillyGlowParticles.visible = false;
					curLightEvent = -1;

					for (who in chars)
					{
						who.color = FlxColor.WHITE;
					}
					phillyStreet.color = FlxColor.WHITE;
				}

			case 1: // turn on
				curLightEvent = FlxG.random.int(0, phillyLightsColors.length - 1, [curLightEvent]);
				var color:FlxColor = phillyLightsColors[curLightEvent];

				if (!phillyGlowGradient.visible)
				{
					doFlash();
					if (ClientPrefs.camZooms)
					{
						FlxG.camera.zoom += 0.5;
						game.camHUD.zoom += 0.1;
					}

					blammedLightsBlack.visible = true;
					blammedLightsBlack.alpha = 1;
					phillyWindowEvent.visible = true;
					phillyGlowGradient.visible = true;
					phillyGlowParticles.visible = true;
				}
				else if (ClientPrefs.flashing)
				{
					var colorButLower:FlxColor = color;
					colorButLower.alphaFloat = 0.25;
					FlxG.camera.flash(colorButLower, 0.5, null, true);
				}

				var charColor:FlxColor = color;
				if (!ClientPrefs.flashing)
					charColor.saturation *= 0.5;
				else
					charColor.saturation *= 0.75;

				for (who in chars)
				{
					who.color = charColor;
				}
				phillyGlowParticles.forEachAlive(function(particle:PhillyGlowParticle)
				{
					particle.color = color;
				});
				phillyGlowGradient.color = color;
				phillyWindowEvent.color = color;

				color.brightness *= 0.5;
				phillyStreet.color = color;

			case 2: // spawn particles
				if (!ClientPrefs.lowQuality && curLightEvent >= 0)
				{
					var particlesNum:Int = FlxG.random.int(8, 12);
					var width:Float = (2000 / particlesNum);
					var color:FlxColor = phillyLightsColors[curLightEvent];
					for (j in 0...3)
					{
						for (i in 0...particlesNum)
						{
							var particle:PhillyGlowParticle = new PhillyGlowParticle(-400
								+ width * i
								+ FlxG.random.float(-width / 5, width / 5),
								phillyGlowGradient.originalY
								+ 200
								+ (FlxG.random.float(0, 125) + j * 40), color);
							phillyGlowParticles.add(particle);
						}
					}
				}
				phillyGlowGradient.bop();
		}
	}

	public function triggerVanillaEvent(eventName:String, value1:String, value2:String):Void
	{
		switch(eventName) {
			case 'Hey!':
				var value:Int = 2;
				switch (value1.toLowerCase().trim())
				{
					case 'bf' | 'boyfriend' | '0':
						value = 0;
					case 'gf' | 'girlfriend' | '1':
						value = 1;
				}

				var time:Float = Std.parseFloat(value2);
				if (Math.isNaN(time) || time <= 0)
					time = 0.6;

				if (value != 0)
				{
					if (game.dad.curCharacter.startsWith('gf'))
					{ // Tutorial GF is actually Dad! The GF is an imposter!! ding ding ding ding ding ding ding, dindinding, end my suffering
						game.dad.playAnim('cheer', true);
						game.dad.specialAnim = true;
						game.dad.heyTimer = time;
					}
					else if (game.gf != null)
					{
						game.gf.playAnim('cheer', true);
						game.gf.specialAnim = true;
						game.gf.heyTimer = time;
					}

					if (PlayState.curStage == 'mall')
					{
						bottomBoppers.animation.play('hey', true);
						heyTimer = time;
					}
				}
				if (value != 1)
				{
					game.boyfriend.playAnim('hey', true);
					game.boyfriend.specialAnim = true;
					game.boyfriend.heyTimer = time;
				}

			case 'Kill Henchmen':
				killHenchmen();
			case 'Dadbattle Spotlight':
				dadbattleSpotlight(value1);
			case 'Philly Glow':
				phillyGlow(value1);
			case 'BG Freaks Expression':
				if (bgGirls != null) bgGirls.swapDanceType();
			case 'Trigger BG Ghouls':
				if (bgGhouls != null)
				{
					bgGhouls.dance(true);
					bgGhouls.visible = true;
				}
		}
	}
}

class BackgroundDancer extends FlxSprite
{
	public function new(x:Float, y:Float)
	{
		super(x, y);

		frames = Path.getSparrowAtlas("limo/limoDancer");
		animation.addByIndices('danceLeft', 'bg dancer sketch PINK', [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14], "", 24, false);
		animation.addByIndices('danceRight', 'bg dancer sketch PINK', [15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29], "", 24, false);
		animation.play('danceLeft');
		antialiasing = ClientPrefs.globalAntialiasing;
	}

	var danceDir:Bool = false;

	public function dance():Void
	{
		danceDir = !danceDir;

		if (danceDir)
			animation.play('danceRight', true);
		else
			animation.play('danceLeft', true);
	}
}

class BackgroundGirls extends FlxSprite
{
	var isPissed:Bool = true;
	public function new(x:Float, y:Float)
	{
		super(x, y);

		// BG fangirls dissuaded
		frames = Path.getSparrowAtlas('weeb/bgFreaks');

		swapDanceType();

		animation.play('danceLeft');
	}

	var danceDir:Bool = false;

	public function swapDanceType():Void
	{
		isPissed = !isPissed;
		if(!isPissed) { //Gets unpissed
			animation.addByIndices('danceLeft', 'BG girls group', [for (i in 0...14) i], "", 24, false);
			animation.addByIndices('danceRight', 'BG girls group', [for (i in 15...30) i], "", 24, false);
		} else { //Pisses
			animation.addByIndices('danceLeft', 'BG fangirls dissuaded', [for (i in 0...14) i], "", 24, false);
			animation.addByIndices('danceRight', 'BG fangirls dissuaded', [for (i in 15...30) i], "", 24, false);
		}
		dance();
	}

	public function dance():Void
	{
		danceDir = !danceDir;

		if (danceDir)
			animation.play('danceRight', true);
		else
			animation.play('danceLeft', true);
	}
}

class TankmenBG extends FlxSprite
{
	public static var animationNotes:Array<Dynamic> = [];
	private var tankSpeed:Float;
	private var endingOffset:Float;
	private var goingRight:Bool;
	public var strumTime:Float;

	public function new(x:Float, y:Float, facingRight:Bool)
	{
		tankSpeed = 0.7;
		goingRight = false;
		strumTime = 0;
		goingRight = facingRight;
		super(x, y);

		frames = Path.getSparrowAtlas('tankmanKilled1');
		animation.addByPrefix('run', 'tankman running', 24, true);
		animation.addByPrefix('shot', 'John Shot ' + FlxG.random.int(1, 2), 24, false);
		animation.play('run');
		animation.curAnim.curFrame = FlxG.random.int(0, animation.curAnim.frames.length - 1);
		antialiasing = ClientPrefs.globalAntialiasing;

		updateHitbox();
		setGraphicSize(Std.int(0.8 * width));
		updateHitbox();
	}

	public function resetShit(x:Float, y:Float, goingRight:Bool):Void
	{
		this.x = x;
		this.y = y;
		this.goingRight = goingRight;
		endingOffset = FlxG.random.float(50, 200);
		tankSpeed = FlxG.random.float(0.6, 1);
		flipX = goingRight;
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);

		visible = (x > -0.5 * FlxG.width && x < 1.2 * FlxG.width);

		if(animation.curAnim.name == "run")
		{
			var speed:Float = (Conductor.chartPosition - strumTime) * tankSpeed;
			if(goingRight)
				x = (0.02 * FlxG.width - endingOffset) + speed;
			else
				x = (0.74 * FlxG.width + endingOffset) - speed;
		}
		else if(animation.curAnim.finished)
		{
			kill();
		}

		if(Conductor.chartPosition > strumTime)
		{
			animation.play('shot');
			if(goingRight)
			{
				offset.x = 300;
				offset.y = 200;
			}
		}
	}
}

class PhillyGlowParticle extends FlxSprite
{
	var lifeTime:Float = 0;
	var decay:Float = 0;
	var originalScale:Float = 1;
	public function new(x:Float, y:Float, color:FlxColor)
	{
		super(x, y);
		this.color = color;

		loadGraphic(Path.image('philly/particle'));
		antialiasing = ClientPrefs.globalAntialiasing;
		lifeTime = FlxG.random.float(0.6, 0.9);
		decay = FlxG.random.float(0.8, 1);
		if(!ClientPrefs.flashing)
		{
			decay *= 0.5;
			alpha = 0.5;
		}

		originalScale = FlxG.random.float(0.75, 1);
		scale.set(originalScale, originalScale);

		scrollFactor.set(FlxG.random.float(0.3, 0.75), FlxG.random.float(0.65, 0.75));
		velocity.set(FlxG.random.float(-40, 40), FlxG.random.float(-175, -250));
		acceleration.set(FlxG.random.float(-10, 10), 25);
	}

	override function update(elapsed:Float)
	{
		lifeTime -= elapsed;
		if(lifeTime < 0)
		{
			lifeTime = 0;
			alpha -= decay * elapsed;
			if(alpha > 0)
			{
				scale.set(originalScale * alpha, originalScale * alpha);
			}
		}
		super.update(elapsed);
	}
}

class PhillyGlowGradient extends FlxSprite
{
	public var originalY:Float;
	public var originalHeight:Int = 400;
	public var intendedAlpha:Float = 1;
	public function new(x:Float, y:Float)
	{
		super(x, y);
		originalY = y;

		loadGraphic(Path.image('philly/gradient'));
		antialiasing = ClientPrefs.globalAntialiasing;
		scrollFactor.set(0, 0.75);
		setGraphicSize(2000, originalHeight);
		updateHitbox();
	}

	override function update(elapsed:Float)
	{
		var newHeight:Int = Math.round(height - 1000 * elapsed);
		if(newHeight > 0)
		{
			alpha = intendedAlpha;
			setGraphicSize(2000, newHeight);
			updateHitbox();
			y = originalY + (originalHeight - height);
		}
		else
		{
			alpha = 0;
			y = -5000;
		}

		super.update(elapsed);
	}

	public function bop()
	{
		setGraphicSize(2000, originalHeight);
		updateHitbox();
		y = originalY;
		alpha = intendedAlpha;
	}
}

class DialogueBox extends FlxSpriteGroup
{
	var box:FlxSprite;

	var curCharacter:String = '';

	var dialogueList:Array<String> = [];

	// SECOND DIALOGUE FOR THE PIXEL SHIT INSTEAD???
	var swagDialogue:FlxTypeText;

	var dropText:FlxText;

	public var finishThing:Void->Void;
	public var nextDialogueThing:Void->Void = null;
	public var skipDialogueThing:Void->Void = null;

	var portraitLeft:FlxSprite;
	var portraitRight:FlxSprite;

	var handSelect:FlxSprite;
	var bgFade:FlxSprite;

	public function new(talkingRight:Bool = true, ?dialogueList:Array<String>)
	{
		super();

		switch (PlayState.SONG.song.toLowerCase())
		{
			case 'senpai':
				FlxG.sound.playMusic(Path.music('Lunchbox'), 0);
				FlxG.sound.music.fadeIn(1, 0, 0.8);
			case 'thorns':
				FlxG.sound.playMusic(Path.music('LunchboxScary'), 0);
				FlxG.sound.music.fadeIn(1, 0, 0.8);
		}

		bgFade = new FlxSprite(-200, -200).makeGraphic(Std.int(FlxG.width * 1.3), Std.int(FlxG.height * 1.3), 0xFFB3DFd8);
		bgFade.scrollFactor.set();
		bgFade.alpha = 0;
		add(bgFade);

		new FlxTimer().start(0.83, function(tmr:FlxTimer)
		{
			bgFade.alpha += (1 / 5) * 0.7;
			if (bgFade.alpha > 0.7)
				bgFade.alpha = 0.7;
		}, 5);

		box = new FlxSprite(-20, 45);

		var hasDialog = false;
		switch (PlayState.SONG.song.toLowerCase())
		{
			case 'senpai':
				hasDialog = true;
				box.frames = Path.getSparrowAtlas('weeb/pixelUI/dialogueBox-pixel');
				box.animation.addByPrefix('normalOpen', 'Text Box Appear', 24, false);
				box.animation.addByIndices('normal', 'Text Box Appear instance 1', [4], "", 24);
			case 'roses':
				hasDialog = true;
				FlxG.sound.play(Path.sound('ANGRY_TEXT_BOX'));

				box.frames = Path.getSparrowAtlas('weeb/pixelUI/dialogueBox-senpaiMad');
				box.animation.addByPrefix('normalOpen', 'SENPAI ANGRY IMPACT SPEECH', 24, false);
				box.animation.addByIndices('normal', 'SENPAI ANGRY IMPACT SPEECH instance 1', [4], "", 24);

			case 'thorns':
				hasDialog = true;
				box.frames = Path.getSparrowAtlas('weeb/pixelUI/dialogueBox-evil');
				box.animation.addByPrefix('normalOpen', 'Spirit Textbox spawn', 24, false);
				box.animation.addByIndices('normal', 'Spirit Textbox spawn instance 1', [11], "", 24);

				var face:FlxSprite = new FlxSprite(320, 170).loadGraphic(Path.image('weeb/spiritFaceForward'));
				face.setGraphicSize(Std.int(face.width * 6));
				add(face);
		}

		this.dialogueList = dialogueList;

		if (!hasDialog)
			return;

		portraitLeft = new FlxSprite(-20, 40);
		portraitLeft.frames = Path.getSparrowAtlas('weeb/senpaiPortrait');
		portraitLeft.animation.addByPrefix('enter', 'Senpai Portrait Enter', 24, false);
		portraitLeft.setGraphicSize(Std.int(portraitLeft.width * PlayState.daPixelZoom * 0.9));
		portraitLeft.updateHitbox();
		portraitLeft.scrollFactor.set();
		add(portraitLeft);
		portraitLeft.visible = false;

		portraitRight = new FlxSprite(0, 40);
		portraitRight.frames = Path.getSparrowAtlas('weeb/bfPortrait');
		portraitRight.animation.addByPrefix('enter', 'Boyfriend portrait enter', 24, false);
		portraitRight.setGraphicSize(Std.int(portraitRight.width * PlayState.daPixelZoom * 0.9));
		portraitRight.updateHitbox();
		portraitRight.scrollFactor.set();
		add(portraitRight);
		portraitRight.visible = false;

		box.animation.play('normalOpen');
		box.setGraphicSize(Std.int(box.width * PlayState.daPixelZoom * 0.9));
		box.updateHitbox();
		add(box);

		box.screenCenter(X);
		portraitLeft.screenCenter(X);

		handSelect = new FlxSprite(1042, 590).loadGraphic(Path.image('weeb/pixelUI/hand_textbox'));
		handSelect.setGraphicSize(Std.int(handSelect.width * PlayState.daPixelZoom * 0.9));
		handSelect.updateHitbox();
		handSelect.visible = false;
		add(handSelect);

		if (!talkingRight)
		{
			// box.flipX = true;
		}

		dropText = new FlxText(242, 502, Std.int(FlxG.width * 0.6), "", 32);
		dropText.font = 'Pixel Arial 11 Bold';
		dropText.color = 0xFFD89494;
		add(dropText);

		swagDialogue = new FlxTypeText(240, 500, Std.int(FlxG.width * 0.6), "", 32);
		swagDialogue.font = 'Pixel Arial 11 Bold';
		swagDialogue.color = 0xFF3F2021;
		swagDialogue.sounds = [FlxG.sound.load(Path.sound('pixelText'), 0.6)];
		add(swagDialogue);
	}

	var dialogueOpened:Bool = false;
	var dialogueStarted:Bool = false;
	var dialogueEnded:Bool = false;

	override function update(elapsed:Float)
	{
		// HARD CODING CUZ IM STUPDI
		if (PlayState.SONG.song.toLowerCase() == 'roses')
			portraitLeft.visible = false;
		if (PlayState.SONG.song.toLowerCase() == 'thorns')
		{
			portraitLeft.visible = false;
			swagDialogue.color = FlxColor.WHITE;
			dropText.color = FlxColor.BLACK;
		}

		dropText.text = swagDialogue.text;

		if (box.animation.curAnim != null)
		{
			if (box.animation.curAnim.name == 'normalOpen' && box.animation.curAnim.finished)
			{
				box.animation.play('normal');
				dialogueOpened = true;
			}
		}

		if (dialogueOpened && !dialogueStarted)
		{
			startDialogue();
			dialogueStarted = true;
		}

		if(PlayerSettings.player1.controls.ACCEPT)
		{
			if (dialogueEnded)
			{
				if (dialogueList[1] == null && dialogueList[0] != null)
				{
					if (!isEnding)
					{
						isEnding = true;
						FlxG.sound.play(Path.sound('clickText'), 0.8);

						if (PlayState.SONG.song.toLowerCase() == 'senpai' || PlayState.SONG.song.toLowerCase() == 'thorns')
							FlxG.sound.music.fadeOut(1.5, 0);

						new FlxTimer().start(0.2, function(tmr:FlxTimer)
						{
							box.alpha -= 1 / 5;
							bgFade.alpha -= 1 / 5 * 0.7;
							portraitLeft.visible = false;
							portraitRight.visible = false;
							swagDialogue.alpha -= 1 / 5;
							handSelect.alpha -= 1 / 5;
							dropText.alpha = swagDialogue.alpha;
						}, 5);

						new FlxTimer().start(1.5, function(tmr:FlxTimer)
						{
							finishThing();
							kill();
						});
					}
				}
				else
				{
					dialogueList.remove(dialogueList[0]);
					startDialogue();
					FlxG.sound.play(Path.sound('clickText'), 0.8);
				}
			}
			else if (dialogueStarted)
			{
				FlxG.sound.play(Path.sound('clickText'), 0.8);
				swagDialogue.skip();

				if(skipDialogueThing != null) {
					skipDialogueThing();
				}
			}
		}

		super.update(elapsed);
	}

	var isEnding:Bool = false;

	function startDialogue():Void
	{
		cleanDialog();
		// var theDialog:Alphabet = new Alphabet(0, 70, dialogueList[0], false, true);
		// dialogue = theDialog;
		// add(theDialog);

		// swagDialogue.text = ;
		swagDialogue.resetText(dialogueList[0]);
		swagDialogue.start(0.04, true);
		swagDialogue.completeCallback = function() {
			handSelect.visible = true;
			dialogueEnded = true;
		};

		handSelect.visible = false;
		dialogueEnded = false;
		switch (curCharacter)
		{
			case 'dad':
				portraitRight.visible = false;
				if (!portraitLeft.visible)
				{
					if (PlayState.SONG.song.toLowerCase() == 'senpai') portraitLeft.visible = true;
					portraitLeft.animation.play('enter');
				}
			case 'bf':
				portraitLeft.visible = false;
				if (!portraitRight.visible)
				{
					portraitRight.visible = true;
					portraitRight.animation.play('enter');
				}
		}
		if(nextDialogueThing != null) {
			nextDialogueThing();
		}
	}

	function cleanDialog():Void
	{
		var splitName:Array<String> = dialogueList[0].split(":");
		curCharacter = splitName[1];
		dialogueList[0] = dialogueList[0].substr(splitName[1].length + 2).trim();
	}
}
