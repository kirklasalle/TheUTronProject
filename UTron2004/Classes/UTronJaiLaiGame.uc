//=============================================================================
// UTronJaiLaiGame
// Dedicated Jai-Lai Digital Court Colosseum game mode for Unreal Tournament 2004.
// Features high-speed kinetic ball volleys, parabolic rear-wall banking,
// and gladiatorial scoring on the elevated Grid court.
//=============================================================================
class UTronJaiLaiGame extends xDeathMatch;

function AddDefaultInventory(Pawn PlayerPawn)
{
    Super.AddDefaultInventory(PlayerPawn);

    if (PlayerPawn.FindInventoryType(class'UTronJaiLaiCesta') == None)
    {
        PlayerPawn.CreateInventory("UTron2004.UTronJaiLaiCesta");
    }
}

defaultproperties
{
    DefaultPlayerClassName="XGame.xPawn"
    ScoreBoardType="XInterface.ScoreBoardDeathMatch"
    HUDType="XInterface.HudCDeathMatch"
    MapPrefix="JL"
    BeaconName="JL"
    GameName="UTron: Jai-Lai Arena"
    Description="Enter the high-velocity Jai-Lai digital court! Equipped with the Cesta arm launcher, fling kinetic plasma orbs with curved spin vectors, bank off parabolic colosseum walls, and intercept enemy volleys for escalating score multipliers."
    MutatorClass="UTron2004.UTronMutator"
}
