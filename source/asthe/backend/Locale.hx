package asthe.backend;

import firetongue.FireTongue;

import haxe.Rest;

using util.StringUtil;

/**
	Handler for translating text and assets in the game

	@author Sunnydev31 (unrealsunnydev)
**/
@:nullSafety
class Locale {
	public static var tongue:Null<FireTongue> = null;

	/**
		Gets an translation string
		@param key String key on files
		@param context The group/context of files that has this key
		@param values Any string that has "`{0}`, `{1}`..." will be replaced with any value inserted following a sequence
		@return String
	**/
	inline public static function getString(key:String = "", context:String = "data", values:Null<Array<Dynamic>> = null):String {
		var str:String = (key.isBlank()) ? "[!]" : key;

		if (tongue != null) {
			str = tongue.get(formatKey(key), context, true) ?? "[!]";

			// we need to prove to nullSafety that 'values' isn't null
			// our function doesn't works here it seems
			@:nullSafety(Off)
			if (!ArrayUtil.isBlank(values)) {
				str = str.format(...values);

				if (str == formatKey(key)) {
					trace("Context '{0}' has a file with missing flags! ({1})".warn(), context, key);
				}
			}
		}

		return str;
	}

	/**
		Gets a translatable file, More optimized for file loading
		@param key Default file path
		@param extension File extension to add ("txt", "png"...), "." will be added automatically
		@return String
	**/
	inline public static function getFile(key:String, extension:String = ""):String {
		if (key.isBlank()) throw "Unable to find a file because the key is blank!";

		var str:String = tongue?.get(key.trim(), "files") ?? key;

		if (!StringUtil.isBlank(extension))
			str += "." + extension;

		return str;
	}

	/**
		Formats the localization key string 
		@param key The key to format
	**/
	inline static private function formatKey(key:String = "") {
		final hideChars = ~/[~&\\\/;:<>#.,'"%?!]/g;
		return hideChars.replace(key.replace(' ', '_'), '').trim().toLowerCase();
	}

	/**
		Initializes the localization system.

		If you want to change the Firetongue's configuration,
		checkout this function!
	**/
	public static function init() {
		tongue ??= new FireTongue(OPENFL, Case.Unchanged);
		tongue?.initialize({
			locale: (ClientPrefs.data.options.language ?? Constants.LANGUAGE_DEFAULT),
			replaceMissing: true,
			checkMissing: true,
			finishedCallback: onLoad
		});
	}

	/** Callback when FireTongue loads the locale. **/
	public static function onLoad():Void {
		trace("Locale loaded as '{0}'".info(), (tongue?.locale ?? "blank!"));
	}
}