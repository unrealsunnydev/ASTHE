package tools;

import sys.io.File;
import sys.FileSystem;

using util.StringUtil;
using StringTools;

class Language {
	static var trans:Map<String, String> = new Map<String, String>(); // Store translations here
	static var curLang:String = #if (target.unicode) lime.system.Locale.currentLocale #else "en_US" #end;

	public static function load() {
		trace(curLang);
		if (curLang != "en_US") {
			if (!FileSystem.exists('_project/translations/$curLang.txt') || curLang == null) {
				trace("Unable to load translation data for language '" + curLang + "'!");
				return;
			}

			var file = File.getContent('_project/translations/${curLang}.txt');

			for (line => text in file.split("\n")) {
				text = text.trim();

				var sep = text.indexOf("=");

				if (sep != -1) {
					var key = text.substr(0, sep);
					var value = text.substr(sep + 1);

					trans.set(key, value);
				}
			}
		}
		return;
	}

	inline public static function t(key:String, ?replaces:Array<Dynamic>):String {
		var str = trans.get(key) ?? key;

		if (replaces != null) {
			str = str.format(replaces);
		}

		str = str.replaceMulti(["\\n","\\t", "\\r"], ["\n", "\t", "\r"]);

		return str;
	}
}