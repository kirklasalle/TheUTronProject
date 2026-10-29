//-----------------------------------------------------------
// Powerup for deadlydisc, Speeds up disc projectiles
//-----------------------------------------------------------
class overclocker extends UTronTournamentPickup;

#exec texture IMPORT name=OverclkIcon FILE=Textures\Overclocker_Icon.PCX

defaultproperties
{
      bIsDockable=True
      Ambient_Energy_Drain=1.000000
      bSafePickup=False
      bCanActivate=True
      ExpireMessage="OverClocker is out of power."
      bAutoActivate=True
      bActivatable=True
      bDisplayableInv=True
      PickupMessage="You got the Overclocker"
      MaxDesireability=1.200000
      Icon=Texture'UTron.OverclkIcon'
      DrawType=DT_Sprite
      Style=STY_Translucent
      Texture=Texture'UTron.OverclkIcon'
      AmbientGlow=128
}
