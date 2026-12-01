# Ice Fishing Simulator Toolkit

A safe, client-side tracker UI for use as a **LocalScript in an experience you own or are authorised to test**.

## Included
- Draggable GUI with Dashboard, Fish Log, Upgrades, Routes and Settings tabs
- Read-only display of public `leaderstats`, if the game exposes them
- Manual fish catch and rarity log
- Session-only rod/reel/lure/cooler/boost checklist
- Route coordinate notes
- No server manipulation, currency/item grants, remote-event abuse, or anti-cheat bypasses

## Install in Roblox Studio
1. Open your own Roblox experience in Studio.
2. In Explorer, open `StarterPlayer > StarterPlayerScripts`.
3. Insert a `LocalScript`.
4. Paste the contents of `Main.lua`.
5. Press Play.

## About GitHub loadstrings
A normal Roblox client does not provide arbitrary GitHub `loadstring` execution. `loadstring` is disabled by default in ordinary experiences and enabling it is a server-side setting for server scripts, not a way to run arbitrary client code in someone else's game. For a legitimate experience, use a ModuleScript/LocalScript workflow and publish updates through your own place.

Do not use this project to bypass another game's server rules.
