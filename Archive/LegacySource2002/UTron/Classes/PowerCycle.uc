// ====================================================================
//  Class:  UTron.PowerCycle
//  Parent: Engine.Ammo
//
//  Ammo and Health all draw from the same source
//
// ====================================================================

class PowerCycle extends Pickup;

//#exec AUDIO IMPORT FILE="Sounds\Pickups\AmmoPickup_4.WAV" NAME="AmmoPick" GROUP="Pickups"

var() travel int AmmoAmount;
var() travel int MaxAmmo;
var() class<ammo> ParentAmmo;    // Class of ammo to be represented in inventory
var() byte UsedInWeaponSlot[10];
var   ammo  PAmmo;

var() int HealingAmount;
var() bool bSuperHeal;

// Network replication
//
replication
{
	// Things the server should send to the client.
	reliable if( bNetOwner && (Role==ROLE_Authority) )
		AmmoAmount;
}

event float BotDesireability(Pawn Bot)
{
	local float desire;
	local int HealMax;
	local Ammo AlreadyHas;

	if ( ParentAmmo != None )
		AlreadyHas = Ammo(Bot.FindInventoryType(ParentAmmo));
	else
		AlreadyHas = Ammo(Bot.FindInventoryType(Class));
	if ( AlreadyHas == None )
		return (0.35 * MaxDesireability);
	if ( AlreadyHas.AmmoAmount == 0 )
		return MaxDesireability;
	if (AlreadyHas.AmmoAmount >= AlreadyHas.MaxAmmo) 
		return -1;
	
	//-----------------------------------------------
	HealMax = Bot.Default.Health;
	if (bSuperHeal) HealMax = HealMax * 2.0;
	desire = Min(HealingAmount, HealMax - Bot.Health);

	if ( (Bot.Weapon != None) && (Bot.Weapon.AIRating > 0.5) )
		desire *= 1.7;
	if ( Bot.Health < 40 )
		return ( FMin(0.03 * desire, 2.2) );
	else
		return ( FMin(0.015 * desire, 2.0) );
	return ( MaxDesireability * FMin(1, 0.15 * MaxAmmo/AlreadyHas.AmmoAmount) );//------------------
}

function PlayPickupMessage(Pawn Other)
{
	Other.ClientMessage(PickupMessage$HealingAmount, 'Pickup');
}

auto state Pickup
{	
	function Touch( actor Other )
	{
		local int HealMax;
		local Pawn P;
			
		if ( ValidTouch(Other) ) 
		{	
			P = Pawn(Other);	
			HealMax = P.default.health;
			if (bSuperHeal) HealMax = HealMax * 2.0;
			if (P.Health < HealMax) 
			{
				if (Level.Game.LocalLog != None)
					Level.Game.LocalLog.LogPickup(Self, P);
				if (Level.Game.WorldLog != None)
					Level.Game.WorldLog.LogPickup(Self, P);
				P.Health += HealingAmount;
				if (P.Health > HealMax) P.Health = HealMax;
				PlayPickupMessage(P);
				PlaySound (PickupSound,,2.5);
				if ( Level.Game.Difficulty > 1 )
					Other.MakeNoise(0.1 * Level.Game.Difficulty);		
				SetRespawn();
			}
		}
	}
}






function bool HandlePickupQuery( inventory Item )
{
	if ( (class == item.class) || 
		(ClassIsChildOf(item.class, class'Ammo') && (class == Ammo(item).parentammo)) ) 
	{
		if (AmmoAmount==MaxAmmo) return true;
		if (Level.Game.LocalLog != None)
			Level.Game.LocalLog.LogPickup(Item, Pawn(Owner));
		if (Level.Game.WorldLog != None)
			Level.Game.WorldLog.LogPickup(Item, Pawn(Owner));
		if (Item.PickupMessageClass == None)
			Pawn(Owner).ClientMessage( Item.PickupMessage, 'Pickup' );
		else
			Pawn(Owner).ReceiveLocalizedMessage( Item.PickupMessageClass, 0, None, None, item.Class );
		item.PlaySound( item.PickupSound );
		AddAmmo(Ammo(item).AmmoAmount);
		item.SetRespawn();
		return true;				
	}
	if ( Inventory == None )
		return false;

	return Inventory.HandlePickupQuery(Item);
}

// This function is called by an actor that wants to use ammo.  
// Return true if ammo exists 
//
function bool UseAmmo(int AmountNeeded)
{
	if (AmmoAmount < AmountNeeded) return False;   // Can't do it
	AmmoAmount -= AmountNeeded;
	return True;
}

// If we can, add ammo and return true.  
// We we are at max ammo, return false
//
function bool AddAmmo(int AmmoToAdd)
{
	If (AmmoAmount >= MaxAmmo) return false;
	AmmoAmount += AmmoToAdd;
	if (AmmoAmount > MaxAmmo) AmmoAmount = MaxAmmo;
	return true;
}

function inventory SpawnCopy( Pawn Other )
{
	local Inventory Copy;

	if ( parentammo != None )
	{
		Copy = spawn(parentammo,Other,,,rot(0,0,0));
		Copy.Tag           = Tag;
		Copy.Event         = Event;
		Copy.Instigator    = Other;
		Ammo(Copy).AmmoAmount = AmmoAmount;
		Copy.BecomeItem();
		Other.AddInventory( Copy );
		Copy.GotoState('');
		if ( Level.Game.ShouldRespawn(self) )
			GotoState('Sleeping');
		else
			Destroy();
		return Copy;
	}
	Copy = Super.SpawnCopy(Other);
	Ammo(Copy).AmmoAmount = AmmoAmount; 
	return Copy;
}

defaultproperties
{
      AmmoAmount=100
      MaxAmmo=100
      ParentAmmo=None
      UsedInWeaponSlot(0)=0
      UsedInWeaponSlot(1)=0
      UsedInWeaponSlot(2)=1
      UsedInWeaponSlot(3)=0
      UsedInWeaponSlot(4)=0
      UsedInWeaponSlot(5)=0
      UsedInWeaponSlot(6)=0
      UsedInWeaponSlot(7)=0
      UsedInWeaponSlot(8)=0
      UsedInWeaponSlot(9)=0
      PAmmo=None
      HealingAmount=100
      bSuperHeal=False
      PickupMessage="You picked up some powerscycles"
      RespawnTime=60.000000
      MaxDesireability=0.800000
      PickupMessageClass=Class'UTron.UTronPickupMessagePlus'
      bClientAnim=True
      Texture=Texture'Engine.S_Ammo'
      AmbientGlow=64
      CollisionRadius=22.000000
      CollisionHeight=8.000000
      bCollideActors=False
      Mass=10.000000
}
