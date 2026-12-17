//-----------------------------------------------------------
// Powerup for deadlydisc, You block a disc and send it back with hostile intent
//-----------------------------------------------------------
class SlapBack extends UTronTournamentpickup;

#exec texture IMPORT name=SlapIcon FILE=Textures\Slapback_Icon.PCX

defaultproperties
{
      bIsDockable=True
      Ambient_Energy_Drain=1.000000
      bSafePickup=False
      bCanActivate=True
      ExpireMessage="Slapback is out of power."
      bAutoActivate=True
      bActivatable=True
      bDisplayableInv=True
      PickupMessage="You got the Slpaback"
      MaxDesireability=1.200000
      Icon=Texture'UTron.SlapIcon'
      DrawType=DT_Sprite
      Style=STY_Translucent
      Texture=Texture'UTron.SlapIcon'
      AmbientGlow=128
}
