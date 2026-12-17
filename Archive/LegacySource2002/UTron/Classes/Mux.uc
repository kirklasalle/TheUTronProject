//-----------------------------------------------------------
// Powerup for deadlydisc, allows multiple discs at once
//-----------------------------------------------------------
class Mux extends UTronTournamentPickup;

#exec texture IMPORT name=MuxIcon FILE=Textures\Mux_Icon.PCX

defaultproperties
{
      bIsDockable=True
      Ambient_Energy_Drain=1.000000
      Usage_Energy_Drain=10.000000
      bCanActivate=True
      ExpireMessage="Multiplexor is out of power."
      bAutoActivate=True
      bActivatable=True
      bDisplayableInv=True
      PickupMessage="You got the Multiplexor"
      MaxDesireability=1.200000
      Icon=Texture'UTron.MuxIcon'
      DrawType=DT_Sprite
      Style=STY_Translucent
      Texture=Texture'UTron.MuxIcon'
      AmbientGlow=128
}
