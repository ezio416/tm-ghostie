g++ sets engine sounds by setting CAudioSource.VolumedB
    this requires a hook to stop the game from setting it back to 0 (always -60 - 0 ?)
quieter does it by CAudioSource.PlugSound.VolumedB which is permanent
CPlugSound handles are safe to hold on to?
looks like g++ uses 2 CPlugSounds so I'm just gonna stick with that

2026-12-27 - get spectating ghost from `NGameGhostClips_SMgr.Ghosts`
-
`CGamePlaygroundUIConfig.Spectator_SetForcedTarget_Ghost(MwId GhostInstanceId)`
- `NGameGhostClips_SMgr` has a buffer (maybe `MwFastBuffer<uint>`) at `+0x80`
- `GhostInstanceId` is the index into this array
- the value at that index is the index into `NGameGhostClips_SMgr.Ghosts` of the ghost we're looking at
- another interesting thing: `NGameGhostClips_SClipPlayerGhost.VisEntUId` (which is a `TSceneUId`, not a great type to work with, so we instead get this value from the ghost by offset) is set to `0xff00000` when not active, but is set to the same ID from a `CSceneVehicleVisState`, so they can be matched up
