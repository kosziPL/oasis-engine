package backend.managers;

enum ContentType {
	BOYFRIEND;		// if 'bf' is a selected character
	GIRLFRIEND;		// if 'gf' is a selected character

	FREAKYMENU;
	MENU_UI;
	MENU_BACKGROUND;
	MENU_SOUNDS;
	FONT;
	NOTE_SKIN;
	NOTE_SPLASH;
	COUNTDOWN;
	RATING_SKIN;
	COMBO_NUM_SKIN;

	GAME_UI;
	GAME_OVER_MUSIC;
}

class ContentPriority
{
	// From top to bottom. packageId is a value
	private static var modPriority:Array<String> = [];

	private static var priorityRegistry:Map<ContentType, String> = [];


}
