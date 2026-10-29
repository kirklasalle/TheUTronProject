class UTronIdentityDiscAttachment extends xWeaponAttachment;

var Actor GlowAttachment;

simulated function PostBeginPlay()
{
    Super.PostBeginPlay();
    if (Level.NetMode != NM_DedicatedServer)
    {
        GlowAttachment = Spawn(class'XEffects.ShockProjElec', self);
        if (GlowAttachment != None)
        {
            GlowAttachment.SetBase(self);
        }
    }
}

simulated function Destroyed()
{
    if (GlowAttachment != None)
    {
        GlowAttachment.Destroy();
    }
    Super.Destroyed();
}

defaultproperties
{
    bHeavy=False
    Mesh=Mesh'Weapons.LinkGun_3rd'
    DrawScale=0.500000
    LightType=LT_Steady
    LightEffect=LE_NonIncidence
    LightBrightness=180.000000
    LightHue=140
    LightRadius=4.000000
}
