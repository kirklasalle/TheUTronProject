// ====================================================================
//  UTron.UTronHubGame
//  Clean-Core v2.0 Peaceful Multi-Server City Hub Gametype.
//  Eliminates unknown defaultproperty bNoWeapons warning (AST-01) and enforces
//  genuinely weaponless peaceful social/portal hub rules.
// ====================================================================
class UTronHubGame extends UTronGameInfo
    config(UTronProject);

var() config bool bPeacefulHub;
var UTronAIMLBridge AIMLBridge;

event PreBeginPlay()
{
    Super.PreBeginPlay();
    AIMLBridge = Spawn(class'UTron.UTronAIMLBridge');
}

event PlayerPawn Login
(
    string Portal,
    string Options,
    out string Error,
    class<PlayerPawn> SpawnClass
)
{
    local PlayerPawn NewPlayer;

    NewPlayer = Super.Login(Portal, Options, Error, SpawnClass);
    if (NewPlayer != None)
    {
        NewPlayer.ClientMessage("=== UTron I/O City Hub ===");
        NewPlayer.ClientMessage("Non-combat transit sector. Step into I/O Ports to enter Game Grid arenas.");
    }
    return NewPlayer;
}

function AddDefaultInventory(Pawn PlayerPawn)
{
    local Inventory Inv, NextInv;

    if (PlayerPawn == None)
        return;

    if (bPeacefulHub)
    {
        for (Inv = PlayerPawn.Inventory; Inv != None; Inv = NextInv)
        {
            NextInv = Inv.Inventory;
            if (Inv.IsA('Weapon'))
            {
                PlayerPawn.DeleteInventory(Inv);
                Inv.Destroy();
            }
        }
        PlayerPawn.Weapon = None;
        PlayerPawn.PendingWeapon = None;
        return;
    }

    Super.AddDefaultInventory(PlayerPawn);
}

function int ReduceDamage(int Damage, name DamageType, Pawn Injured, Pawn InstigatedBy)
{
    if (bPeacefulHub)
        return 0;
    return Super.ReduceDamage(Damage, DamageType, Injured, InstigatedBy);
}

defaultproperties
{
    bPeacefulHub=True
    DefaultWeapon=None
    HUDType=Class'UTron.UTronHUD'
    ScoreBoardType=Class'UTron.UTronFFAScoreBoard'
    MapListType=Class'UTron.RedigitizedMaplist'
    MapPrefix="UTron-IO"
    BeaconName="HUB"
    GameName="UTron I/O City Hub"
    bDeathMatch=False
    FragLimit=0
    TimeLimit=0
}
