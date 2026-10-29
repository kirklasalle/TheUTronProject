//-----------------------------------------------------------
// Disc Multiplication Pickup... allows holder to fire several discs in a row
//-----------------------------------------------------------
class DMP extends UTronTournamentPickup;

#exec texture IMPORT name=DMPIcon FILE=Textures\hud_ico_disc_multi_shot.pcx

defaultproperties
{
      bIsDockable=True
      Usage_Energy_Drain=10.000000
      ExpireMessage="Multidisc is out of power."
      bDisplayableInv=True
      PickupMessage="You got the MultiDisc"
      PickupViewMesh=LodMesh'UTron.Pyramid'
      MaxDesireability=1.200000
      PickupSound=Sound'UnrealShare.Pickups.GenPickSnd'
      Icon=Texture'UTron.DMPIcon'
      DrawType=DT_Sprite
      Style=STY_Translucent
      Texture=Texture'UTron.DMPIcon'
      Mesh=LodMesh'UTron.Pyramid'
      AmbientGlow=64
      Fatness=157
      bMeshEnviroMap=True
      CollisionRadius=20.000000
      CollisionHeight=13.500000
      LightBrightness=255
      LightHue=170
      LightSaturation=255
      LightRadius=5
      LightPeriod=64
      LightPhase=255
      Mass=10.000000
}
