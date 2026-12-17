//=============================================================================
// UTronArena
// Changes weapons to UTron Weapons ONLY
//=============================================================================
class UTronArena expands Arena
config(UTronArena);

enum EtronItems
{
	Skip,
	Translocator,
	DeadlyDisc,
	EnergyStick,
	MPLP,
	ut_biorifle,
	Supershockrifle,
	SuperSniperRifle,
};

var() config string NewDefaultWeapon;

var() config EtronItems new_Translocator;
var() config EtronItems new_ImpactHammer;
var() config EtronItems new_Enforcer;
var() config EtronItems new_ShockRifle;
var() config EtronItems new_PulseGun;
var() config EtronItems new_Ripper;
var() config EtronItems new_Minigun2;
var() config EtronItems new_UT_Eightball;

function string enum2string(EtronItems en, string old)
{
	if(en==SKIP) return old;
	else if(en==Translocator) 	return "botpack.translocator";
	else if(en==DeadlyDisc)		return "UTron.DeadlyDisc";
	else if(en==EnergyStick)	return "UTron.EnergyStick";
	else if(en==MPLP)		return "UTron.MPLP";
	else if(en==ut_biorifle)	return "botpack.ut_biorifle";
	else if(en==Supershockrifle)	return "botpack.supershockrifle";
	else if(en==SuperSniperRifle)	return "botpack.sniperRifle";
}

function PreBeginPlay()
{
	local class<ammo> ammotype;
	local class<weapon> other;

	if( instr(NewDefaultWeapon,".")==-1 ) WeaponString = "Botpack." $ NewDefaultWeapon;
	else WeaponString = NewDefaultWeapon;
	other=class<weapon>(DynamicLoadObject(WeaponString, class'Class'));
	if(other!=None) DefaultWeapon=other;
	else
	{
		if( instr(NewDefaultWeapon,".")==-1 ) WeaponString = "UTron." $ NewDefaultWeapon;
		else WeaponString = NewDefaultWeapon;
		DefaultWeapon = class<weapon>(DynamicLoadObject(WeaponString, class'Class'));
	}
	WeaponName = DefaultWeapon.Name;
	AmmoString = string(DefaultWeapon.Default.AmmoName);
	ammotype = class<ammo>( DynamicLoadObject( AmmoString, class'Class') );
	AmmoName = ammotype.Name;
}

function bool AlwaysKeep(Actor Other)
{
	local bool bTemp;

	if ( Other.IsA(WeaponName) )
	{
		Weapon(Other).PickupAmmoCount = Weapon(Other).AmmoName.Default.MaxAmmo;
		return true;
	}
	if ( Other.IsA(AmmoName) )
	{
		Ammo(Other).AmmoAmount = Ammo(Other).MaxAmmo;
		return true;
	}

	if ( NextMutator != None )
		return ( NextMutator.AlwaysKeep(Other) );
	return false;
}

function bool ReplaceWith(actor Other, string aClassName)
{
	local Actor A;
	local class<Actor> aClass;

	if ( Other.IsA('Inventory') && (Other.Location == vect(0,0,0)) )
		return false;
	aClass = class<Actor>(DynamicLoadObject(aClassName, class'Class'));
	if ( aClass != None )

		A = Spawn(aClass,SELF,Other.tag,Other.Location, Other.Rotation);
///////////// Owner set to self to prevent multiple replacing///////////////////////////////

	if ( Other.IsA('Inventory') )
	{
		if ( Inventory(Other).MyMarker != None )
		{
			Inventory(Other).MyMarker.markedItem = Inventory(A);
			if ( Inventory(A) != None )
				Inventory(A).MyMarker = Inventory(Other).MyMarker;
			Inventory(Other).MyMarker = None;
		}
		else
		{
			Inventory(A).bHeldItem = true;
			Inventory(A).Respawntime = 0.0;
		}
	}
	if ( A != None )
	{
		A.event = Other.event;
		A.tag = Other.tag;
		return true;
	}
	return false;
}

function bool CheckReplacement(Actor Other, out byte bSuperRelevant)
{
	if ( Other.IsA('Weapon') && !Other.IsA(DefaultWeapon.Name) && Other.Owner!=SELF )
	{
		if(Other.IsA('Translocator')) {
			ReplaceWith(Other, enum2string(new_Translocator,"Botpack.Translocator"));
			return false;
		}else if(Other.IsA('ImpactHammer')) {
			ReplaceWith(Other, enum2string(new_ImpactHammer,"Botpack.ImpactHammer"));
			return false;
		}else if(Other.IsA('Enforcer')) {
			ReplaceWith(Other, enum2string(new_Enforcer,"Botpack.Enforcer"));
			return false;
		}else if(Other.IsA('ShockRifle')) {
			ReplaceWith(Other, enum2string(new_ShockRifle,"Botpack.ShockRifle"));
			return false;
		}else if(Other.IsA('PulseGun')) {
			ReplaceWith(Other, enum2string(new_PulseGun,"Botpack.PulseGun"));
			return false;
		}else if(Other.IsA('Ripper')) {
			ReplaceWith(Other, enum2string(new_Ripper,"Botpack.Ripper"));
			return false;
		}else if(Other.IsA('Minigun2')) {
			ReplaceWith(Other, enum2string(new_Minigun2,"Botpack.Minigun2"));
			return false;
		}else if(Other.IsA('UT_EightBall')) {
			ReplaceWith(Other, enum2string(new_UT_EightBall,"Botpack.UT_EightBall"));
			return false;
		}
	}

/*	if ( Other.IsA('Ammo') )
	{
		if (AmmoString == "")
			return false;
		else if ((AmmoString != "") && !Other.IsA(AmmoName))
		{
			ReplaceWith(Other, AmmoString);
			return false;
		}
	}
*/
	bSuperRelevant = 0;
	return true;
}

defaultproperties
{
     NewDefaultWeapon="DeadlyDisc"
     new_ShockRifle=EnergyStick
     new_PulseGun=LogicProbe
     new_Ripper=DeadlyDisc
     new_Minigun2=SuperSniperRifle
     new_UT_Eightball=GrnLauncher
}
