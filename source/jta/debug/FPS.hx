package jta.debug;

import jta.Paths;
import haxe.Timer;
import openfl.events.Event;
import openfl.system.System;
import openfl.text.TextField;
import openfl.text.TextFormat;
import flixel.util.FlxStringUtil;
#if !web
import jta.external.memory.Memory;
#end

/**
 * Class for displaying FPS and memory usage in the game.
 * @author Joalor64
 */
class FPS extends TextField
{
	public var borderSize:Int = 1;

	private final borders:Array<TextField> = new Array<TextField>();

	/**
	 * Array to store timestamps for FPS calculation.
	 */
	var times:Array<Float> = [];

	/**
	 * How often the text is refreshed, in milliseconds. Changing the text re-lays out this field and its
	 * 8 border copies, so doing it every frame costs more than the counter is worth.
	 */
	public var updateInterval:Float = 250;

	/**
	 * When the text was last refreshed.
	 */
	var lastUpdate:Float = 0;

	/**
	 * Highest memory use seen so far (only used on web).
	 */
	var webPeak:Float = 0;

	public function new(x:Float, y:Float, color:Int, ?font:String):Void
	{
		super();

		var border:TextField;
		for (i in 0...8)
		{
			borders.push(border = new TextField());
			border.selectable = false;
			border.mouseEnabled = false;
			border.autoSize = LEFT;
			border.multiline = true;
			border.width = 1024;
			border.height = 768;
		}

		text = '';
		this.x = x;
		this.y = y;
		width = 1024;
		height = 768;
		selectable = false;
		defaultTextFormat = new TextFormat(Paths.font((font != null) ? font : 'main'), 12, color);

		addEventListener(Event.ENTER_FRAME, function(_):Void
		{
			final now:Float = Timer.stamp() * 1000;
			times.push(now);
			while (times[0] < now - 1000)
				times.shift();

			if (!visible || now - lastUpdate < updateInterval)
				return;
			lastUpdate = now;

			var mem:Float;
			var memPeak:Float;
			#if !web
			mem = Memory.getCurrentUsage();
			memPeak = Memory.getPeakUsage();
			#else
			mem = System.totalMemory;
			if (mem > webPeak)
				webPeak = mem;
			memPeak = webPeak;
			#end

			final newText:String = 'FPS: ${times.length}\nMEM: ${FlxStringUtil.formatBytes(mem)} / ${FlxStringUtil.formatBytes(memPeak)}';
			if (newText != text)
				text = newText;

			textColor = (times.length < FlxG.drawFramerate * 0.5) ? 0xFFFF0000 : 0xFFFFFFFF;
		});

		addEventListener(Event.REMOVED, function(_):Void
		{
			for (border in borders)
				this.parent.removeChild(border);
		});

		addEventListener(Event.ADDED, function(_):Void
		{
			for (border in borders)
				this.parent.addChildAt(border, this.parent.getChildIndex(this));
		});
	}

	@:noCompletion override function set_visible(value:Bool):Bool
	{
		for (border in borders)
			border.visible = value;

		if (value)
			lastUpdate = 0;

		return super.set_visible(value);
	}

	@:noCompletion override function set_defaultTextFormat(value:TextFormat):TextFormat
	{
		for (border in borders)
		{
			border.defaultTextFormat = value;
			border.textColor = 0xFF000000;
		}
		return super.set_defaultTextFormat(value);
	}

	@:noCompletion override function set_x(x:Float):Float
	{
		for (i in 0...8)
			borders[i].x = x + ([0, 3, 5].contains(i) ? borderSize : [2, 4, 7].contains(i) ? -borderSize : 0);
		return super.set_x(x);
	}

	@:noCompletion override function set_y(y:Float):Float
	{
		for (i in 0...8)
			borders[i].y = y + ([0, 1, 2].contains(i) ? borderSize : [5, 6, 7].contains(i) ? -borderSize : 0);
		return super.set_y(y);
	}

	@:noCompletion override function set_text(text:String):String
	{
		for (border in borders)
			border.text = text;
		return super.set_text(text);
	}
}
