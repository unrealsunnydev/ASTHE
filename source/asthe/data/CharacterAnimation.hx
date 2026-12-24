package asthe.data;

typedef CharacterAnimation = {
	/** Name of the animation **/
	name:String,

	/** How should your animation be displayed? **/
	?displayName:String,

	/** Which sprite sheet your animation use? **/
	?sheet:String,

	/** Name in SparrowAtlas file **/
	?prefix:String,

	/** Frames per second of this animation **/
	?fps:Float,

	/** Does this animation loops? **/
	?loop:Bool,

	/**
		Offset to apply in this animation
		*Only when it's played*
	**/
	?offset:Array<Int>,

	/**
		Frame indices to use
		You can sort here if needed
	**/
	?indices:Array<Int>
}