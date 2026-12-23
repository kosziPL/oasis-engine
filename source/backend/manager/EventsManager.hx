package backend.manager;

enum EventValueTypes {
	STRING(?defaultValue: String);
	INT(min: Int, max: Int, jump: Int = 1);
	FLOAT(min: Float, max: Float, jump: Float = 1.0);
	BOOL(defaultValue: Bool = false);
	SELECTION(of: Array<String>);
}

typedef EventValueDefinition = {
	var name: String;
	var type: EventValueTypes;
}

typedef EventDefinition = {
	var name: String;
//	var values: Array<EventValueDefinition>;			// ACTUALLY FOR FUTURE EVENT SYSTEM

	var value1: String;
	var value2: String;
}

class EventsManager
{

}
