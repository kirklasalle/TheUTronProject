//-----------------------------------------------------------
//
//-----------------------------------------------------------
class MPLPbooster extends UTronTournamentPickup;

function Touch( actor Other )
     {
          local MPLP d;
          local Inventory Copy;

          if ( Pawn(Other)!=None && Pawn(Other).bIsPlayer)
          {
               d = MPLP(Pawn(Other).FindInventoryType(class'DispersionPistol'));
               if ( (d != None) && (d.PowerLevel < 10) )
               //     ActivateSound = PowerUpSounds[d.PowerLevel];
               Level.Game.PickupQuery(Pawn(Other), Self);
          }
     }

defaultproperties
{
      PickupMessage="MPLP Boosted!"
      PickupViewMesh=Mesh'UnrealShare.WeaponPowerUpMesh'
}
