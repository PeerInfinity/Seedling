package Pickups
{
	import net.flashpunk.Entity;
	import net.flashpunk.graphics.Spritemap;
	import net.flashpunk.FP;
	import Scenery.Tile;
	/**
	 * ⛓⛓ THE ARCHIPELAGO CHEST: an AP location that stands where a vanilla
	 * `Chest` stood, and is opened the way that chest is opened.
	 *
	 * Built from `<apitem x=… y=… tag="<n>" look="<name>" kind="chest"/>`
	 * (`Game.as`, the `apitem` loop). An `apitem` without `kind` is still the
	 * 8x8 overlap pickup, `APItem`.
	 *
	 * KEPT FROM `Chest.as` (the solver and the rules read these):
	 *  - a `Solid` 16x16 box (origin 8,8) while shut, at the same half-tile
	 *    offset, on the same layer;
	 *  - it opens only for a player on the one-pixel line under its bottom
	 *    edge, inset 2 px each side (`Chest.as:62-63`), and only while no
	 *    other `Solid` (a `Cover`) overlaps it;
	 *  - once opened it is passable (`type = ""`), fades for 60 updates and
	 *    is removed; `check()` removes it on a later entry once its slot is
	 *    cleared.
	 *
	 * DIFFERENT FROM `Chest.as`, ON PURPOSE:
	 *  - NO `checkBySeal()`. Vanilla removes every chest, and clears its slot,
	 *    once all the seal parts are held. Here seal parts are items placed
	 *    anywhere, so that would either destroy an unchecked location or,
	 *    because the clear is the check report, hand its item out without
	 *    anyone reaching it. A location is checked only by opening it.
	 *  - NO `SealPiece` and no seal-index draw on open: this class GRANTS
	 *    NOTHING, as for `APItem`. The slot clear is `Game.pendingCheck`, and
	 *    the host grants the item.
	 *  - NO `Rng` draw at all. Vanilla draws `Rng.cos()` in a field
	 *    initialiser (the unused `coins`) and again inside
	 *    `Music.playSound("Chest")`. The sound here names its index (0, the
	 *    only one in `soundChest`), so the audio is the same and no stream
	 *    moves; `APItem` draws none either.
	 *  - The sprite is the chest's; `look` is not drawn.
	 */
	public class APChest extends Entity
	{
		[Embed(source = "../../assets/graphics/Chest.png")] private static var imgChest:Class;
		private var sprChest:Spritemap = new Spritemap(imgChest, 16, 16);

		private const openTimerMax:int = 60;
		private var openTimer:int = 0;
		private var tag:int;

		/** p4h: READ-ONLY, for `Bot.botActivators`. */
		public function get tagReadout():int { return tag; }

		public function APChest(_x:int, _y:int, _tag:int)
		{
			super(_x + Tile.w / 2, _y + Tile.h / 2, sprChest);
			sprChest.centerOO();
			type = "Solid";
			setHitbox(16, 16, 8, 8);
			layer = -(y - originY);
			tag = _tag;
		}

		override public function check():void
		{
			super.check();
			if (tag >= 0 && !Game.checkPersistence(tag))
			{
				FP.world.remove(this);
			}
		}

		override public function update():void
		{
			var m:int = 2; //The distance to check from the edges of the chest
			if (!collide("Solid", x, y) && FP.world.collideLine("Player", x - originX + m, y - originY + height + 1, x - originX + width - 2 * m, y - originY + height + 1))
			{
				open();
			}
			timerStep();
		}

		public function open():void
		{
			if (sprChest.frame == 0)
			{
				Music.playSound("Chest", 0);
				sprChest.frame = 1;
				openTimer = openTimerMax;
				type = "";
				// The check report (`Game.pendingCheck`): the same clear
				// `APItem.removed()` writes, at the frame the chest opens.
				Game.setPersistence(tag, false);
			}
		}

		public function timerStep():void
		{
			if (openTimer > 0)
			{
				openTimer--;
				sprChest.alpha = Math.min(openTimer / (openTimerMax / 3), 1);
				if (openTimer <= 0)
				{
					FP.world.remove(this);
				}
			}
		}
	}
}
