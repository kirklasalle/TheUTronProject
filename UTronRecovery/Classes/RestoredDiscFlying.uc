class RestoredDiscFlying extends UTron.DiscFlying;

var DeadlyDisc RestorationWeapon;

replication
{
    reliable if (Role == ROLE_Authority)
        RestorationWeapon;
}

simulated function SetUp()
{
    local Inventory Boost;
    local PlayerPawn P;

    // The installed parent dereferences myHUD on dedicated servers.
    Velocity = Speed * vector(Rotation);
    if (Instigator != None)
    {
        if (RestorationWeapon == None)
            RestorationWeapon = DeadlyDisc(Instigator.Weapon);
        Boost = Instigator.FindInventoryType(class'UTron.overclocker');
        if (Boost != None && overclocker(Boost).UseCharge(1.0) > 0)
        {
            Velocity *= 4;
            MaxSpeed *= 4;
            maxdv *= 4;
            homingdv *= 4;
            fastseek *= 4;
            maxfill = 50;
        }
        if (Instigator.HeadRegion.Zone.bWaterZone)
            bHitWater = True;
    }
    oldvel = Velocity;
    previous_location = Location;
    oldyaw = Rotation.Yaw;
    P = PlayerPawn(Instigator);
    if (P != None && UTronHUD(P.myHUD) != None)
        UTronHUD(P.myHUD).Disc = Self;
}

simulated function NotifyCatch()
{
    if (bClone)
        return;
    if (RestorationWeapon != None && !RestorationWeapon.bDeleteMe
        && RestorationWeapon.Owner == Instigator)
    {
        if (!RestorationWeapon.IsInState('Catching'))
            RestorationWeapon.GotoState('Catching');
    }
    else if (Role == ROLE_Authority && Instigator != None && Instigator.Health > 0)
        Log("[UTron Beta Restoration] WARNING: returning disc has no surviving owning weapon.");
}

simulated function Caught()
{
    NotifyCatch();
    Destroy();
}

simulated event Destroyed()
{
    NotifyCatch();
    Super(Projectile).Destroyed();
}

defaultproperties
{
    Mesh=LodMesh'UTronRecovery.BetaDiscProj'
}
