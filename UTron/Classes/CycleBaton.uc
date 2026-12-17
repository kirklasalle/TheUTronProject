class CycleBaton extends TournamentWeapon;

#exec OBJ LOAD FILE=..\Textures\UTronDiscs.utx
#exec MESH IMPORT MESH=CycleBatonRod ANIVFILE=Models\CycleBatonRod_a.3d DATAFILE=Models\CycleBatonRod_d.3d MLOD=0
#exec MESH ORIGIN MESH=CycleBatonRod X=-50 Y=0 Z=0 PITCH=64 YAW=-64
#exec MESH SEQUENCE MESH=CycleBatonRod SEQ=All STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW MESHMAP=CycleBatonRod MESH=CycleBatonRod
#exec MESHMAP SCALE MESHMAP=CycleBatonRod X=0.13923 Y=0.13923 Z=0.27846
#exec MESHMAP SETTEXTURE MESHMAP=CycleBatonRod NUM=0 TEXTURE=UTronDiscs.Base.metalDisc_01

replication
{
    reliable if (Role < ROLE_Authority)
        ServerMountCycle;
}

function ServerMountCycle()
{
    local CyclePawn Rider;

    if (Role != ROLE_Authority)
        return;
    Rider = CyclePawn(Owner);
    if (Rider == None)
    {
        if (Pawn(Owner) != None)
            Pawn(Owner).ClientMessage("Cycle Baton requires a LightCycle rider.");
        return;
    }
    if (Rider.Weapon != Self)
        return;
    Rider.TryMountCycle();
}

function Fire(float Value)
{
    ServerMountCycle();
}

simulated function bool ClientFire(float Value)
{
    ServerMountCycle();
    return True;
}

function AltFire(float Value)
{
    if (Pawn(Owner) != None)
        Pawn(Owner).ClientMessage("Select the Cycle Baton and use primary Fire to mount.");
}

simulated function bool ClientAltFire(float Value)
{
    return False;
}

simulated function PlaySelect() {}
simulated function TweenSelect() {}
simulated function TweenDown() {}
simulated function PlayIdleAnim() {}

simulated event RenderOverlays(Canvas C)
{
    local color SavedColor;
    local font SavedFont;
    local float SavedX, SavedY, Width, Height;

    if (CyclePawn(Owner) == None || Pawn(Owner).Health <= 0
        || !CyclePawn(Owner).bCycleDismounted)
        return;
    Super.RenderOverlays(C);
    SavedColor = C.DrawColor;
    SavedFont = C.Font;
    SavedX = C.CurX;
    SavedY = C.CurY;
    C.DrawColor.R = 0;
    C.DrawColor.G = 255;
    C.DrawColor.B = 255;
    C.Font = C.SmallFont;
    C.StrLen("CYCLE BATON: PRIMARY FIRE TO MOUNT", Width, Height);
    C.SetPos(FMax(0.0, (C.ClipX - Width) * 0.5), C.ClipY * 0.85);
    C.DrawText("CYCLE BATON: PRIMARY FIRE TO MOUNT", False);
    C.DrawColor = SavedColor;
    C.Font = SavedFont;
    C.SetPos(SavedX, SavedY);
}

defaultproperties
{
    ItemName="Cycle Baton"
    PickupMessage="You got the Cycle Baton."
    InventoryGroup=8
    AutoSwitchPriority=1
    bCanThrow=False
    bWeaponStay=False
    bHideWeapon=False
    PlayerViewMesh=Mesh'CycleBatonRod'
    PickupViewMesh=Mesh'CycleBatonRod'
    ThirdPersonMesh=Mesh'CycleBatonRod'
    Mesh=Mesh'CycleBatonRod'
    PlayerViewOffset=(X=2.500000,Y=-1.000000,Z=-2.000000)
    PlayerViewScale=0.100000
    PickupViewScale=0.100000
    ThirdPersonScale=0.100000
    bUnlit=True
    MultiSkins(0)=Texture'UTronDiscs.Base.metalDisc_01'
    AIRating=-1.000000
}
