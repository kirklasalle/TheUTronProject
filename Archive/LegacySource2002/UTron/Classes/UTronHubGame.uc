// ====================================================================
//  Class:  UTron.UTronHubGame
//  Parent: UTron.UTronGameInfo
//
//  -=ViRTUAL INTERACTiVE=-
//  UTron City Hub Social Server Ruleset
//  Provides persistent city-scale non-lethal community hangout spaces,
//  social chat spaces, I/O Port server jumping, and conversational AI.
// ====================================================================

class UTronHubGame extends UTronGameInfo;

var() string HubCityName;
var() string HubMotD;

event PostBeginPlay()
{
    Super.PostBeginPlay();
    Log("=================================================");
    Log("  UTron Digital City Hub Server Initialized");
    Log("  City Sector: " $ HubCityName);
    Log("=================================================");
}

event playerpawn Login
(
    string Portal,
    string Options,
    out string Error,
    class<playerpawn> SpawnClass
)
{
    local PlayerPawn NewPlayer;

    NewPlayer = Super.Login(Portal, Options, Error, SpawnClass);
    if (NewPlayer != None)
    {
        NewPlayer.ClientMessage("Welcome to the Digital City Hub: " $ HubCityName);
        NewPlayer.ClientMessage("Hub Announcement: " $ HubMotD);
        NewPlayer.ClientMessage("Step into I/O Ports to transport to remote game servers.");
    }
    return NewPlayer;
}

// Disable lethal combat in the social hub city
function int ReduceDamage(int Damage, name DamageType, pawn injured, pawn instigatedBy)
{
    return 0; // Absolute safety in the social city hub
}

defaultproperties
{
    HubCityName="Tron City Metropolis (Sector 0)"
    HubMotD="Peaceful Program Gathering Zone. Respect all Users & Programs."
    bNoWeapons=True
    bCanViewOthers=True
    BeaconName="UTronHub"
    GameName="UTron City Hub"
}
