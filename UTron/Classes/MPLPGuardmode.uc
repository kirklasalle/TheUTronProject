//-----------------------------------------------------------
//
//-----------------------------------------------------------
class MPLPGuardmode extends UTronTournamentPickup;


function Touch( actor Other )
     {
          local MPLP d;
          local Inventory Copy;

          if ( Pawn(Other)!=None && Pawn(Other).bIsPlayer)
          {
               d = MPLP(Pawn(Other).FindInventoryType(class'UTron.MPLP'));
               if ( (d != None)  )
               Level.Game.PickupQuery(Pawn(Other), Self);
          }
     }

defaultproperties
{
      PickupViewMesh=LodMesh'UnrealShare.ArmorM'
}
