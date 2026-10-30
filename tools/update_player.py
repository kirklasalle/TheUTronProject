def update_utronplayer_dying(path):
    with open(path, 'r', encoding='latin1') as f:
        content = f.read()

    target_start = "state Dying"
    idx = content.find(target_start)
    if idx == -1:
        print(f"Target 'state Dying' not found in {path}")
        return

    # find the closing brace of state Dying
    end_idx = content.find("}\n             /*", idx)
    if end_idx == -1:
        end_idx = content.find("}\r\n             /*", idx)
    if end_idx == -1:
        end_idx = content.find("}", idx + 20) + 1
    else:
        end_idx += 1

    new_state = """state Dying
{
ignores SeePlayer, HearNoise, KilledBy, Bump, HitWall, HeadZoneChange, FootZoneChange, ZoneChange, SwitchWeapon, Falling, PainTimer;

    function ServerReStartPlayer()
    {
        if ( Level.NetMode == NM_Client )
            return;
        if ( Level.Game.RestartPlayer(self) )
        {
            bHidden = false;
            SetPhysics(PHYS_Falling);
            Level.Game.StartPlayer(self);
            if ( Mesh != None )
                PlayWaiting();
            ClientReStart();
        }
    }

    exec function Fire( optional float F )
    {
        ServerReStartPlayer();
    }

    exec function AltFire( optional float F )
    {
        ServerReStartPlayer();
    }

    function BeginState()
    {
        Super.BeginState();
        Deadwaittime = Level.TimeSeconds;
        SetTimer(1.5, false);
    }

    function endstate()
    {
       log(" *pawn*  exiting dying state, restartstate is "$PlayerRestartState);
       super.EndState();
    }

    function timer()
    {
       Fire();
    }
}"""

    content = content[:idx] + new_state + content[end_idx:]
    with open(path, 'w', encoding='latin1') as f:
        f.write(content)
    print(f"Successfully updated {path}")

update_utronplayer_dying('G:/UnrealTournament/UTron/Classes/UTronTournamentPlayer.uc')
update_utronplayer_dying('D:/Projects/GameDevelopment/TheUTronProject/UTron/Classes/UTronTournamentPlayer.uc')
