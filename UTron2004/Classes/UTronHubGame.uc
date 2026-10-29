//=============================================================================
// UTronHubGame
// Dedicated Social City Hub Server Ruleset for Unreal Tournament 2004.
// Non-lethal community metropolis providing social spaces, spectator hubs,
// interactive I/O Port gateways to remote game servers, and conversational AI.
//=============================================================================
class UTronHubGame extends xDeathMatch;

var() string HubCityName;
var() string HubMotD;

event PostBeginPlay()
{
    Super.PostBeginPlay();
    Log("=================================================");
    Log("  UTron2004 Digital City Hub Server Initialized");
    Log("  City Sector: " $ HubCityName);
    Log("=================================================");
}

event PlayerController Login
(
    string Portal,
    string Options,
    out string Error
)
{
    local PlayerController PC;

    PC = Super.Login(Portal, Options, Error);
    if (PC != None)
    {
        PC.ClientMessage("Welcome to the Digital City Hub: " $ HubCityName);
        PC.ClientMessage("Hub Announcement: " $ HubMotD);
        PC.ClientMessage("Step onto I/O Ports to transport to remote arena servers.");
    }
    return PC;
}

// Absolute non-lethal protection in the social hub city
function int ReduceDamage(int Damage, pawn injured, pawn instigatedBy, vector HitLocation, out vector Momentum, class<DamageType> DamageType)
{
    Momentum = vect(0,0,0);
    return 0;
}

defaultproperties
{
    HubCityName="I/O Metropolitan Core 01"
    HubMotD="Preserve the Digital Frontier. All Programs Welcome."
    GameName="UTron: Digital City Hub"
    Description="Non-lethal social community metropolis. Connect with fellow programs, explore massive architecture, and transport to match servers via I/O Port gateways."
    bAllowWeaponThrowing=False
    bAllowTaunts=True
}
