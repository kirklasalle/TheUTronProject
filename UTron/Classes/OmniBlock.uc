//-----------------------------------------------------------
// OmniBlock pickup, makes blocks effective from all directions
//-----------------------------------------------------------
class OmniBlock extends UTronTournamentPickup;

#exec texture IMPORT name=OmniIcon FILE=Textures\Omniblock_Icon.PCX
/*
var UT_ShieldBeltEffect MyEffect;
var() string TeamFireTextureStrings[4];
var() string TeamTextureStrings[4];
var firetexture TeamFireTextures[4];
var texture TeamTextures[4];
var int TeamNum;

event float BotDesireability( pawn Bot )
{
	local inventory Inv;

	for ( Inv=Bot.inventory; Inv!=None; Inv=Inv.inventory )
		if ( Inv.IsA('RelicDefenseInventory') )
			return -1; //can't pickup up shieldbelt if have defense relic

	return Super.BotDesireability(Bot);
}

function bool HandlePickupQuery( inventory Item )
{
	local Inventory I;

	if (item.class == class)
	{
		// remove other armors
		for ( I=Owner.Inventory; I!=None; I=I.Inventory )
			if ( I.bIsAnArmor && (I != self) )
				I.Destroy();
	}

	return Super.HandlePickupQuery(Item);
}

function ArmorImpactEffect(vector HitLocation)
{
	if ( Owner.IsA('PlayerPawn') )
	{
		PlayerPawn(Owner).ClientFlash(-0.05,vect(400,400,400));
		PlayerPawn(Owner).PlaySound(DeActivateSound, SLOT_None, 2.7*PlayerPawn(Owner).SoundDampening);
	}
	if ( MyEffect != None )
	{
		//MyEffect.Texture = MyEffect.LowDetailTexture;
		MyEffect.ScaleGlow = 4.0;
		MyEffect.Fatness = 255;
		SetTimer(0.8, false);
	}
}


//function Timer()
//{
//	if ( MyEffect != None )
//	{
//		//MyEffect.Fatness = MyEffect.Default.Fatness;
//		MyEffect.Fatness = 255;
//		SetEffectTexture();
//	}
//}


function Destroyed()
{
	if ( Owner != None )
	{
		Owner.SetDefaultDisplayProperties();
		if( Owner.Inventory != None )
			Owner.Inventory.SetOwnerDisplay();
	}
	if ( MyEffect != None )
		MyEffect.Destroy();
	Super.Destroyed();
}

function PickupFunction(Pawn Other)
{
	local Inventory I;
	local UTronTournamentPickup OmniBlock;

	MyEffect = Spawn(class'UT_ShieldBeltEffect', Other,,Other.Location, Other.Rotation);
	MyEffect.Mesh = Owner.Mesh;
	MyEffect.DrawScale = Owner.Drawscale;
	MyEffect.Texture = TeamFireTextures[TeamNum];
	TeamNum = Other.PlayerReplicationInfo.Team;
	SetEffectTexture();

//	I = Pawn(Owner).FindInventoryType(class'OmniBlock');
//	if (( I != None ) && ( dockslot == -1 ) )
//		MyEffect.bHidden = true;
//		else
//		MyEffect.bHidden = false;
//
//	I = Pawn(Owner).FindInventoryType(class'OmniBlock');
//	if ( I != None )
//		MyEffect.Fatness = 255;
//
//	if ( MyEffect != None )
//	{
//		//MyEffect.Fatness = MyEffect.Default.Fatness;
//		MyEffect.Fatness = 255;
//	}
}

function SetEffectTexture()
{
	if ( TeamNum != 3 )
		MyEffect.ScaleGlow = 0.5;
	else
		MyEffect.ScaleGlow = 1.0;
	MyEffect.ScaleGlow *= (0.25 + 0.75 * Charge/Default.Charge);
	if ( TeamFireTextures[TeamNum] == None )
		TeamFireTextures[TeamNum] =FireTexture(DynamicLoadObject(TeamFireTextureStrings[TeamNum], class'Texture'));
	MyEffect.Texture = TeamFireTextures[TeamNum];
	if ( TeamTextures[TeamNum] == None )
		TeamTextures[TeamNum] = Texture(DynamicLoadObject(TeamTextureStrings[TeamNum], class'Texture'));
	MyEffect.LowDetailTexture = TeamTextures[TeamNum];
}
*/

defaultproperties
{
      bIsDockable=True
      Ambient_Energy_Drain=1.000000
      bSafePickup=False
      bCanActivate=True
      ExpireMessage="Omniblock is out of power."
      bAutoActivate=True
      bActivatable=True
      bDisplayableInv=True
      PickupMessage="You got the Omniblock"
      RespawnTime=60.000000
      Charge=150
      ArmorAbsorption=100
      AbsorptionPriority=10
      MaxDesireability=1.200000
      DeActivateSound=Sound'UnrealShare.Pickups.Sbelthe2'
      Icon=Texture'UTron.OmniIcon'
      bOwnerNoSee=True
      RemoteRole=ROLE_DumbProxy
      DrawType=DT_Sprite
      Style=STY_Translucent
      Texture=Texture'UTron.OmniIcon'
      AmbientGlow=128
}
