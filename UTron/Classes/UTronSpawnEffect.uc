// ====================================================================
//  UTron.UTronSpawnEffect
//  Non-blocking team-colored digitization rez effect (v2.0).
// ====================================================================
class UTronSpawnEffect extends ForceFieldProj;

#exec OBJ LOAD FILE=..\Sounds\UTronMedia1.uax PACKAGE=UTronMedia1
#exec OBJ LOAD FILE=..\Textures\Belt_fx.utx PACKAGE=UnrealShare.Belt_fx

var Texture TeamSpawnSkins[5];

simulated function PostBeginPlay()
{
    local Pawn P;
    local byte TeamIdx;

    Super.PostBeginPlay();
    SetCollision(False, False, False);

    P = Pawn(Owner);
    TeamIdx = 4;
    if (P != None && P.PlayerReplicationInfo != None && P.PlayerReplicationInfo.Team < 4)
        TeamIdx = P.PlayerReplicationInfo.Team;

    MultiSkins[1] = TeamSpawnSkins[TeamIdx];
    if (HasAnim('Grow'))
        PlayAnim('Grow', 3.0);
    if (Charge < 10)
        Charge = 10;
}

function Initialize(Pawn Other, bool bOut)
{
    if (Other != None && Other.PlayerReplicationInfo != None && Other.PlayerReplicationInfo.Team < 4)
        MultiSkins[1] = TeamSpawnSkins[Other.PlayerReplicationInfo.Team];
}

defaultproperties
{
    TeamSpawnSkins(0)=FireTexture'UnrealShare.Belt_fx.ShieldBelt.RedShield'
    TeamSpawnSkins(1)=FireTexture'UnrealShare.Belt_fx.ShieldBelt.BlueShield'
    TeamSpawnSkins(2)=FireTexture'UnrealShare.Belt_fx.ShieldBelt.Greenshield'
    TeamSpawnSkins(3)=FireTexture'UnrealShare.Belt_fx.ShieldBelt.N_Shield'
    TeamSpawnSkins(4)=FireTexture'UnrealShare.Belt_fx.ShieldBelt.BlueShield'
    DrawScale=2.500000
    bCollideActors=False
    bBlockActors=False
    bBlockPlayers=False
    CollisionRadius=24.000000
    CollisionHeight=48.000000
    LifeSpan=2.000000
}
