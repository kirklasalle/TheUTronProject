"""One-off migration: replace `state Dying` in UTronTournamentPlayer.uc.

Safe by default: importing does nothing, and running without --apply only
reports what would change. Paths must be passed explicitly. The patch is
refused unless the end of the state can be located unambiguously.

    python update_player.py UTron/Classes/UTronTournamentPlayer.uc           # dry run
    python update_player.py --apply UTron/Classes/UTronTournamentPlayer.uc
"""

import argparse
import sys


def update_utronplayer_dying(path, apply=False):
    """Returns True if the file needs (or received) the patch."""
    with open(path, 'r', encoding='latin1') as f:
        content = f.read()

    target_start = "state Dying"
    idx = content.find(target_start)
    if idx == -1:
        print(f"Target 'state Dying' not found in {path}")
        return False

    # The closing brace of state Dying is followed by a commented-out block.
    end_marker = "}\n             /*"
    end_idx = content.find(end_marker, idx)
    if end_idx == -1:
        print(f"End of 'state Dying' not found unambiguously in {path}; refusing to patch")
        return False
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

    if content[idx:end_idx] == new_state:
        print(f"Already patched: {path}")
        return False

    if not apply:
        print(f"[dry run] Would replace {end_idx - idx} chars of 'state Dying' in {path}")
        return True

    content = content[:idx] + new_state + content[end_idx:]
    with open(path, 'w', encoding='latin1') as f:
        f.write(content)
    print(f"Successfully updated {path}")
    return True


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("paths", nargs="+", help="UTronTournamentPlayer.uc files to patch")
    parser.add_argument("--apply", action="store_true", help="write changes (default is a dry run)")
    args = parser.parse_args(argv)
    for path in args.paths:
        update_utronplayer_dying(path, apply=args.apply)
    return 0


if __name__ == "__main__":
    sys.exit(main())
