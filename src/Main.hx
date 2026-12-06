package mods.friend_only_bug_fix;

import brain.stateMachine.State;
import brain.stateMachine.StateMachine;
import mods.api.Context;
import mods.api.Mod;
import stateMachine.mainStateMachine.LoadingScreenState;
import stateMachine.mainStateMachine.ReloadTownState;
import stateMachine.mainStateMachine.RunState;
import stateMachine.mainStateMachine.TownState;

/**
 * The game's Next and retry buttons load the next dungeon without the Friends Only choice, so it opens
 * public. This keeps the choice made at the map's Battle button and gives it back to every dungeon you
 * start yourself (Next, retry, a restart mod) until you press Battle again. Joining a friend is left alone.
 */
class Main extends Mod {
	var ctx:Context;
	var mainMachine:StateMachine;
	var loading:LoadingScreenState;
	var fromTown = false;
	// The last Battle's choice. For this session only, like the map's checkbox.
	var chosen:Null<Bool>;

	override public function init(ctx:Context):Void {
		this.ctx = ctx;
	}

	override public function ready(ctx:Context):Void {
		mainMachine = ctx.core.facade.mainStateMachine;
		// Hooked here, after every mod's init, so this write comes after any other mod's.
		ctx.core.onStateExit(exited);
		ctx.core.onStateEnter(entered);
	}

	function entered(machine:StateMachine, state:State):Void {
		if (machine != mainMachine || !Std.isOfType(state, LoadingScreenState))
			return;
		loading = cast state;
		// From town with a dungeon to load: the map's Battle button, the only one that sends the choice.
		if (fromTown && loading.mapNodeID != 0 && chosen != loading.friendsOnly) {
			chosen = loading.friendsOnly;
			ctx.log('Battle: Friends Only ${chosen ? "on" : "off"}');
		}
	}

	function exited(machine:StateMachine, state:State):Void {
		if (machine != mainMachine)
			return;
		fromTown = Std.isOfType(state, TownState);
		if (chosen == null || !(Std.isOfType(state, ReloadTownState) || Std.isOfType(state, RunState)))
			return;
		// The next dungeon is already written but not requested yet. A friend join has no dungeon id
		// (setting the friend clears it), so it keeps the game's own value.
		if (loading.mapNodeID != 0 && loading.friendsOnly != chosen) {
			loading.friendsOnly = chosen;
			ctx.log('next dungeon: Friends Only ${chosen ? "on" : "off"} restored');
		}
	}

	override public function dispose():Void {
		mainMachine = null;
		loading = null;
	}
}
