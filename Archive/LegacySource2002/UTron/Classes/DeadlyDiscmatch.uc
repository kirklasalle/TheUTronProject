//-----------------------------------------------------------
//
//DeadlyDiscmatch
//
//-----------------------------------------------------------
class DeadlyDiscmatch expands Deathmatchplus;


function AddDefaultInventory( pawn PlayerPawn )
{
     local Weapon NewWeapon;
     local Bot B;

     if ( PlayerPawn.IsA('Spectator') || (bRequireReady && (CountDown > 0)) )
          return;

     // Spawn disc
     GiveWeapon(PlayerPawn, "UTron.DeadlyDisc");

//     Super.AddDefaultInventory(PlayerPawn);

     if ( bUseTranslocator && (!bRatedGame || bRatedTranslocator) )
     {
          // Spawn Translocator.
          if( PlayerPawn.FindInventoryType(class'Translocator')==None )
          {
               newWeapon = Spawn(class'Translocator');
               if( newWeapon != None )
               {
                    newWeapon.Instigator = PlayerPawn;
                    newWeapon.BecomeItem();
                    PlayerPawn.AddInventory(newWeapon);
                    newWeapon.GiveAmmo(PlayerPawn);
                    newWeapon.SetSwitchPriority(PlayerPawn);
                    newWeapon.WeaponSet(PlayerPawn);
               }
          }
     }

     B = Bot(PlayerPawn);
     if ( B != None )
          B.bHasImpactHammer = (B.FindInventoryType(class'ImpactHammer') != None);
}

defaultproperties
{
     FragLimit=30
     TourneyMessage="Greetings Program!"
     bNoMonsters=False
}
