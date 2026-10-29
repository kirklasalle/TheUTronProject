// ====================================================================
//  Class:  UTron.UTronTournamentPickup
//  Parent: Botpack.TournamentPickup
//
//  <Enter a description here>
// ====================================================================

class UTronTournamentPickup extends TournamentPickup;//Pickup;

var bool bIsDockable; // set true to allow powerup to be activated/decativated
                      // and docked in the players hud

var int dockslot; // if dockslot == -1 then undocked
var int stashslot;

// vars below set amount of energy sapped from user when pickup is active
// or when pickup actually gets used
// ambient drain is the nmber of power cycles per second used up while
// active, useage drain gets taken every time a pickup is used.

var float Ambient_Energy_Drain, Usage_Energy_Drain;
var bool bSafePickup; // controls whether pickup can fully drain health of
                      // player when used
var int DeactivateThreshold; //energy level at which pickup will auto deactivate if bsafepickup=true
var int oldslot, oldcharge;

// TODO  kill player when health is drained to zero on unsfe pickups





replication
  {
    reliable if(role==role_authority )
       dockslot;
  }


simulated event PostNetBeginPlay()
{
  // hopefully this only gets called on new copies on clients
  log(" *pickup* postnet registering with HUD "$self$" owner = "$owner$"  "$RegisterWithHud(self));
  if(Ambient_Energy_Drain >0) settimer((1.0/ambient_energy_drain),true);
}


simulated function bool registerWithHud(utronTournamentpickup item)
{
  local playerpawn ppowner;
  local UtronHud UTHud;

  // spawncopy chain of events ends up setting item instigator to the
  // actual pawn that's being given this item

 if (playerpawn(item.instigator) != none) ppowner = playerpawn(item.Instigator);
 else
    {
      log("owner not a playerpawn, owner = "$item.instigator);
      return(false);
    }

 if( ppowner.MyHud.isa('UtronHud') ) UTHud = UtronHud(ppowner.MyHud);
 else
 {
   log(" owner hud not a utronhud it was a "$ppowner.MyHud);
    return(false);
 }
 return(UTHud.AddToStash(item));
}

// don't forget to remove from stash when necessary too!

function inventory SpawnCopy( pawn Other )     //called when pickup is picked up and given to pawn
{
     local inventory Copy;
     local Inventory I;



     Copy = Super.SpawnCopy(Other);
     log(" *pickup* copy spawned, copy is: "$copy);
     if(role == role_Authority) log(" *pickup* registering with HUD "$RegisterWithHud(utrontournamentpickup(copy)));
     if(Ambient_Energy_Drain >0) copy.settimer(1.0,true);
     return Copy;
}

simulated function float usecharge( float amount )
{
 if(dockslot == -1) return(0);
 if(pawn(owner).Health <= (Usage_Energy_Drain * amount) )
   {
     if(bSafePickup)
       {
        // play 'not enough energy to use this'  message and sound
        return(0);
       }
     else pawn(owner).TakeDamage((Usage_Energy_Drain * amount),none,vect(0,0,0),vect(0,0,0),'None');
   }
 pawn(owner).Health -= amount * Usage_Energy_Drain;

 return (Pawn(owner).Health);
}

function timer()
{
  local int temphealth;
//  log(" *pickup* Timer called in "$self$" dockslot = "$dockslot);
  if(dockslot==-1) return;
  temphealth = pawn(owner).Health;
  temphealth = temphealth - Ambient_energy_Drain;
  if(bSafePickup && temphealth <= DeactivateThreshold)
    {
      pawn(owner).Health = DeactivateThreshold;
      utronHUD(playerpawn(owner).myHUD).undockit(dockslot);
      return;
    }
  if(temphealth > 1)  // if this will still leave owner alive then just subtract health
        pawn(owner).Health = temphealth;
  else  // otherwise call takedamage so death occurs properly
    {
      log(" *pickup*  calling takedamage in pickup timer, temphealth = "@temphealth);
      pawn(owner).TakeDamage(ambient_Energy_Drain,none,vect(0,0,0),vect(0,0,0),'None');
    }
}


function FireEffect();

function BecomeItem()
{
	local Bot B;
	local Pawn P;

	super.BecomeItem();

	if ( Instigator.IsA('Bot') || Level.Game.bTeamGame || !Level.Game.IsA('DeathMatchPlus')
		|| DeathMatchPlus(Level.Game).bNoviceMode
		|| (DeathMatchPlus(Level.Game).NumBots > 4) )
		return;

	// let high skill bots hear pickup if close enough
	for ( P=Level.PawnList; P!=None; P=P.NextPawn )
	{
		B = Bot(p);
		if ( (B != None)
			&& (VSize(B.Location - Instigator.Location) < 800 + 100 * B.Skill) )
		{
			B.HearPickup(Instigator);
			return;
		}
	}
}
/*  this is just for replication test purposes, comment out for release
simulated event tick(float deltatime)
{
 //log(" *pickup* ticking pickup "$self);

  if (dockslot != oldslot)
     {
       log(" *pickup* dockslot changed! obj = "$self$" dockslot = "$dockslot$" old = "$oldslot );
       oldslot=dockslot;
       charge = dockslot;
     }

 if(role==role_authority )
   {
     log( "decrementing charge on server "$self);
     charge --;
   }

  if (charge != oldcharge)
     {
       log(" *pickup* charge changed! obj = "$self$" charge = "$charge$" old = "$oldcharge );
       oldcharge=charge;
     }
}
*/

defaultproperties
{
      bIsDockable=False
      dockslot=-1
      stashslot=0
      Ambient_Energy_Drain=0.000000
      Usage_Energy_Drain=0.000000
      bSafePickup=True
      DeactivateThreshold=10
      oldslot=-1
      oldcharge=50
      ExpireMessage="[some item] is out of power."
      PickupMessage="You got the [some item]"
      RespawnTime=10.000000
      Charge=50
      PickupSound=Sound'UTronMedia1.SFX.SFXGeneric09'
      ActivateSound=Sound'UnrealShare.Pickups.HEALTH1'
      bAlwaysRelevant=True
      bReplicateInstigator=True
      bGameRelevant=True
      NetPriority=4.000000
}
