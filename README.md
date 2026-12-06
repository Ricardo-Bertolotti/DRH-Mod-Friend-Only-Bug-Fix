# Friend Only Bug Fix

A mod for [Dungeon Rampage Haxe](https://github.com/Tutez64/Dungeon-Rampage-Haxe), made from [DRH-Mods-Template](https://github.com/Tutez64/DRH-Mods-Template).

<!-- drh:show -->
In the game, a dungeon you start private ("Play with friends only" ticked on the map) only stays private until its end. When you press Next, or retry the same dungeon, the next one opens public and strangers can join.

With this mod, Next and retry keep the choice you made the last time you pressed Battle on the map: private stays private, public stays public. The choice is kept until you press Battle again, through:

- Next, to the next dungeon,
- retry, the same dungeon again,
- the restart of a restart mod,
- leaving to town or joining a friend's game: the next dungeon you start yourself gets your choice back.

Joining a friend puts you in the friend's game as it is: the mod does not change that game. The choice lasts for the session, like the map's checkbox, and starts again from the map's Battle button after the game restarts.

Nothing to set and no key bound. It only restores your own choice: nothing extra is sent to the server.
<!-- /drh:show -->

## How it works

Two things in the game hold the private choice:

- **The map's checkbox**, "Play with friends only" in the Battle pop-up (`UIMapBattlePopup`). Ticking it sets `IsPrivate`, and a static (`sPersistedPrivateToggle`) keeps it ticked for the rest of the session. That is only what the pop-up shows: it is read when you press **Battle** on the map, nowhere else.
- **The dungeon request's flag**, `LoadingScreenState.friendsOnly`. It is the value that decides whether the dungeon is private: the loading screen sends it to the server (`MatchMaker.RequestEntry`) with the dungeon to load. `MainStateMachine.enterLoadingScreenState(..., makePrivate)` writes it each time a dungeon is loaded:
  - Battle on the map passes the checkbox (`makePrivate = IsPrivate`);
  - Next and retry, at the end of a dungeon (`UIDistributedDungeonNextFloorSection`), pass nothing, so `makePrivate` takes its default, `false`: **the bug**;
  - joining a friend passes `false` too, since you enter the friend's game.

So the checkbox can stay ticked while the dungeon you play is public: the tick only applies at the next Battle from the map.

The mod keeps `friendsOnly` as it was when you pressed Battle on the map. When a dungeon you start yourself is about to be requested (after Next, retry or a restart mod has written it, before the loading screen sends it), it sets `friendsOnly` back to that value. A friend join has no dungeon id, only the friend, so the mod leaves it as the game wrote it.

It reads and writes only the loading screen's public `mapNodeID` and `friendsOnly`, on the game's state changes: no per-frame work, nothing stored on disk.

## License

GPL-3.0, see [LICENSE](LICENSE).
