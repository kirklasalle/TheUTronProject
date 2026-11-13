class DiscVisualOnlyTest extends UTronRecovery.BetaRestoration;

var PlayerPawn TestPlayer;
var DeadlyDisc TestDisc;
var int Phase;
var string LoginError;

function Timer()
{
    Super.Timer();
    if (Phase == 0)
    {
        TestPlayer = Level.Game.Login("", "?Name=VisualOnly?Class=UTron.Tron",
            LoginError, class'UTron.Tron');
        if (TestPlayer == None || LoginError != "")
        {
            Log("[DISC VISUAL ONLY] FAIL: Login=" $ LoginError);
            SetTimer(0, False);
            return;
        }
        TestDisc = Spawn(class'UTron.DeadlyDisc');
        if (TestDisc == None)
        {
            Log("[DISC VISUAL ONLY] FAIL: disc spawn");
            SetTimer(0, False);
            return;
        }
        TestDisc.GiveTo(TestPlayer);
        TestDisc.GiveAmmo(TestPlayer);
        TestPlayer.Weapon = TestDisc;
        TestDisc.PlayerViewMesh = None;
        TestDisc.Mesh = None;
        Phase = 1;
        return;
    }
    if (TestDisc.PlayerViewMesh == LodMesh'UTronRecovery.BetaDisc'
        && TestDisc.HasAnim('Attack1')
        && TestPlayer.FindInventoryType(class'UTron.JaiLai') == None
        && !Level.Game.IsA('UTronArcadeGame'))
        Log("[DISC VISUAL ONLY] PASS: existing disc repaired outside arcade; no DOT loadout granted.");
    else
        Log("[DISC VISUAL ONLY] FAIL: visual repair or loadout scope");
    SetTimer(0, False);
}
