/*
	Sunnydev31 (@unrealsunnydev) - Last Edition: 2026-06-04
	You are allowed to use, modify and redistribute this code
	Credit is not needed, but are appreciated.
*/

package asthe.options.substates;

import flixel.util.FlxSave;

class Data extends SubStateManager {
	var opt = [
		"Reset All Data",
		"Reset Playable Data",
		"Reset Settings"
	];
	var grp:FlxTypedGroup<AstheText>;
	var curSelected:Int = 0;
	var curSlot:Int = 0;

	public function new() {
		super();

		var bg:AstheSprite = new AstheSprite().createGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
		bg.alpha = 0.5;
		add(bg);

		var title:AstheBitmapText = AstheBitmapText.createAngelCode(FlxG.width/2, 8, Locale.getString("title_data", "options"), "Roco");
		title.x -= title.width/2;
		add(title);

		grp = new FlxTypedGroup<AstheText>();
		add(grp);

		for (i => str in opt) {
			var txt = AstheText.create(FlxG.width/2,100,Locale.getString(str,"options"));
			txt.y += (18 * i);
			txt.ID = i;
			grp.add(txt);
		}
	}

	override public function update(elapsed:Float) {
		if (controls.UP || controls.DOWN) {
			changeSelection(controls.DOWN ? 1 : -1);
		}

		if (controls.ACCEPT) {
			selectOption(opt[curSelected]);
		}

		if (controls.BACK) {
			AstheSound.playSound(ConstantSound.MENU_BACK);
			close();
		}
	}

	function changeSelection(change:Int = 0) {
		if (ArrayUtil.isBlank(opt) || ArrayUtil.isBlank(grp.members)) {
			if (change != 0)
				AstheSound.playSound(ConstantSound.FAIL);
			return;
		}

		if (change != 0)
			AstheSound.playSound(ConstantSound.MENU_SCROLL);

		curSelected = FlxMath.wrap(curSelected + change, 0, opt.length - 1);

		grp?.forEach(function(txt:AstheText) {
			txt.color = (txt.ID == curSelected) ? (ClientPrefs.data.options.accentColors ? SystemUtil.ACCENT_COLOR : FlxColor.YELLOW) : FlxColor.WHITE;
		});
	}

	function selectOption(opt:String) {
		opt = opt.toLowerCase();

		switch (opt) {
			case "reset all data":
				ClientPrefs.resetAllSettings();
				for (i in 0...Constants.SAVE_ENTRY_LIMIT)
					ClientPrefs.deleteSlot(i);
			case "reset playable data": ClientPrefs.deleteSlot(curSlot);
			default: trace("Invalid option: " + opt);
		}

		return;
	}
}
