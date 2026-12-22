package backend.managers;

typedef AchievementDefinition = {
	var packageId: String;
	var displayName: String;
	var icon:String;		// This icon is being searched in images/achievements, so there you must type only file name
	var showWhenLocked:Bool;
	var unlockWhen:Void->Bool;
}

class AchievementManager
{
	private static var achievementsRegistry:Map<String, AchievementDefinition> = [];
}
