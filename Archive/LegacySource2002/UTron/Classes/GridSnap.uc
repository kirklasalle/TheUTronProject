//-----------------------------------------------------------
// Powerup for deadlydisc, Speeds up disc target lockon
//-----------------------------------------------------------
class GridSnap extends UTronTournamentPickup;

#exec texture IMPORT name=SnapIcon FILE=Textures\GridSnap_Icon.PCX

defaultproperties
{
      bIsDockable=True
      Ambient_Energy_Drain=1.000000
      bSafePickup=False
      bCanActivate=True
      ExpireMessage="GridSnap is out of power."
      bAutoActivate=True
      bActivatable=True
      bDisplayableInv=True
      PickupMessage="You got the GridsSnap"
      MaxDesireability=1.200000
      Icon=Texture'UTron.SnapIcon'
      DrawType=DT_Sprite
      Style=STY_Translucent
      Texture=Texture'UTron.SnapIcon'
      AmbientGlow=128
}
