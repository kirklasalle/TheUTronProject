// =======================================================================
//  Class:  UTron.EMS
//  Parent: Botpack.UT_ShieldBelt
//
//========================================================================
// EMS
//========================================================================
class EMS extends UTronTournamentPickup;

var UT_ShieldBeltEffect MyEffect;
var() string TeamFireTextureStrings[4];
var() string TeamTextureStrings[4];
var firetexture TeamFireTextures[4]; 
var texture TeamTextures[4];
var int TeamNum;

var bool bEnabled; // EMS is in use?

var sound ActivateSND;

event float BotDesireability( pawn Bot )
{
	local inventory Inv;

	for ( Inv=Bot.inventory; Inv!=None; Inv=Inv.inventory )
		if ( Inv.IsA('RelicDefenseInventory') )
			return -1; //can't pickup up shieldbelt if have defense relic

	return Super.BotDesireability(Bot);
}

/*
// Toggle EMS
exec function EMSToggle()
{
  bEnabled = !bEnabled;
  Owner.PlaySound(Sound'UnrealShare.Pickups.FSHLITE1',,1.5*Pawn(Owner).SoundDampening);
  //HandlePickupQuery();
}


//==========================================================

function bool HandlePickupQuery( inventory Item )
//function Touch( actor Other)
{
   	local Inventory I;
	local EMS ems;
	local Pawn p;
	
	
	//ems = EMS
        log("Entered Mutate!!");
    
     if(Pawn(Owner) != None  && Pawn(Owner).IsA('UTronTournamentPlayer') )// && other.IsA('PlayerPawn')
     {
          if( PlayerPawn(Owner).bExtra1 !=0)
	  log( "Looking for EMS" );
		Pawn(Owner).FindInventoryType( class'EMS' );
		Pawn(Owner).clientmessage("EMS Online",'CriticalEvent');
               	ems.bActive = !ems.bActive;
                        log("bActive has just been toggled to "$ems.bActive );
			if( ems.bActive )
			{
	                        Pawn(Owner).ClientMessage("EMS has just been toggled ON!",'CriticalEvent');
				if( ems.MyEffect != None ) //unhide MyEffect
				{
					I = Pawn(Owner).FindInventoryType(class'UT_Invisibility');
					if ( I != None )
						ems.MyEffect.bHidden = true;
					else
						ems.MyEffect.bHidden = false;
				}
					
			} else
			{
				Pawn(Owner).ClientMessage("EMS has just been toggled OFF!",'CriticalEvent');
				ems.MyEffect.bHidden = true;
			}
		}

}
*/
//============================================================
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
/*
state Activated
{

     function float UseCharge(float Amount)
     {
          local float TempCharge;
          Charge = Charge - Amount;
          if(charge <=0)
          {
            usedup();
            return(0.0);
          }
          else return(charge);
     }



     function EndState()
     {
          if ( Owner.IsA('PlayerPawn') )
               PlayerPawn(Owner).ClientAdjustGlow(0.1,vect(-100,-20,0));
          Owner.AmbientSound=None;
          Owner.LightType=LT_None;
          Owner.AmbientGlow=0;
          bActive = false;
     }
Begin:
     PlaySound(ActivateSound);
     Owner.AmbientSound=ActivateSND;
     if ( Owner.IsA('PlayerPawn') )
          PlayerPawn(Owner).ClientAdjustGlow(-0.1,vect(100,20,0));
     Owner.LightType=LT_Steady;
     Owner.LightRadius=6;
     Owner.LightEffect=LE_NonIncidence;
     Owner.LightSaturation=40;
     //Owner.LightHue=225;//need to try a case switch for team colors
     Owner.LightBrightness=255;
     Owner.AmbientGlow=255;
}

state DeActivated
{
Begin:
   settimer(0.0,false); // stop using charge
}

*/

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
function Timer()
{
	if ( MyEffect != None )
	{
		MyEffect.Fatness = MyEffect.Default.Fatness;
		//SetEffectTexture();
		MyEffect.Texture = TeamFireTextures[TeamNum];
	}
}	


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

	MyEffect = Spawn(class'UT_ShieldBeltEffect', Other,,Other.Location, Other.Rotation); 
	MyEffect.Mesh = Owner.Mesh;
	MyEffect.DrawScale = Owner.Drawscale;
	
	TeamNum = Other.PlayerReplicationInfo.Team;
	MyEffect.Texture = TeamFireTextures[TeamNum];
	/*
	if ( Level.Game.bTeamGame && (Other.PlayerReplicationInfo != None) )
		TeamNum = Other.PlayerReplicationInfo.Team;
	else
		//TeamNum = 3;
		TeamNum = 1;
	SetEffectTexture();
	*/
	
	I = Pawn(Owner).FindInventoryType(class'UT_Invisibility');
	if ( I != None )
		MyEffect.bHidden = true;
	
}
/*
function SetEffectTexture()
{
	//if ( TeamNum != 1 )
		//MyEffect.ScaleGlow = 0.5;
	//else
	MyEffect.ScaleGlow = 1.0;
	MyEffect.ScaleGlow *= (0.25 + 0.75 * Charge/Default.Charge);
	
	if ( TeamNum == 0 )
		MyEffect.Texture = TeamFireTextures'UnrealShare.Belt_fx.ShieldBelt.RedShield';
		
		
		
	if ( TeamFireTextures[TeamNum] == None )
		TeamFireTextures[TeamNum] = FireTexture(DynamicLoadObject(TeamFireTextureStrings[TeamNum], class'Texture'));
	
	MyEffect.Texture = TeamFireTextures[TeamNum];
	if ( TeamTextures[TeamNum] == None )
		TeamTextures[TeamNum] = Texture(DynamicLoadObject(TeamTextureStrings[TeamNum], class'Texture'));
	MyEffect.LowDetailTexture = TeamTextures[TeamNum];
}
*/


function int ArmorAbsorbDamage(int Damage, name DamageType, vector HitLocation)
{
	local int ArmorDamage;

        if( bActive )
        {
		if ( DamageType != 'Drowned' )
			ArmorImpactEffect(HitLocation);
		if( (DamageType!='None') && ((ProtectionType1==DamageType) || (ProtectionType2==DamageType)) )
			return 0;
	
		if (DamageType=='Drowned') Return Damage;
	
		ArmorDamage = (Damage * ArmorAbsorption) / 100;
		if( ArmorDamage >= Charge )
		{
			ArmorDamage = Charge;
			Destroy();
		}
		else 
			Charge -= ArmorDamage;
		return (Damage - ArmorDamage);
	}
	return Damage;
}
	

defaultproperties
{
      MyEffect=None
      TeamFireTextureStrings(0)="UnrealShare.Belt_fx.ShieldBelt.RedShield"
      TeamFireTextureStrings(1)="UnrealShare.Belt_fx.ShieldBelt.BlueShield"
      TeamFireTextureStrings(2)="UnrealShare.Belt_fx.ShieldBelt.Greenshield"
      TeamFireTextureStrings(3)="UnrealShare.Belt_fx.ShieldBelt.N_Shield"
      TeamTextureStrings(0)="UnrealShare.Belt_fx.ShieldBelt.newred"
      TeamTextureStrings(1)="UnrealShare.Belt_fx.ShieldBelt.newblue"
      TeamTextureStrings(2)="UnrealShare.Belt_fx.ShieldBelt.newgreen"
      TeamTextureStrings(3)="UnrealShare.Belt_fx.ShieldBelt.newgold"
      TeamFireTextures(0)=FireTexture'UnrealShare.Belt_fx.ShieldBelt.RedShield'
      TeamFireTextures(1)=FireTexture'UnrealShare.Belt_fx.ShieldBelt.BlueShield'
      TeamFireTextures(2)=FireTexture'UnrealShare.Belt_fx.ShieldBelt.Greenshield'
      TeamFireTextures(3)=FireTexture'UnrealShare.Belt_fx.ShieldBelt.N_Shield'
      TeamTextures(0)=Texture'UnrealShare.Belt_fx.ShieldBelt.newred'
      TeamTextures(1)=Texture'UnrealShare.Belt_fx.ShieldBelt.newblue'
      TeamTextures(2)=Texture'UnrealShare.Belt_fx.ShieldBelt.newgreen'
      TeamTextures(3)=Texture'UnrealShare.Belt_fx.ShieldBelt.newgold'
      TeamNum=0
      bEnabled=False
      ActivateSND=Sound'UTronMedia.SFX.SFXlitebeem'
      bCanActivate=True
      bActivatable=True
      bDisplayableInv=True
      bActive=True
      PickupMessage="You got the EMS."
      ItemName="EMS"
      RespawnTime=60.000000
      PickupViewMesh=LodMesh'Botpack.ShieldBeltMeshM'
      ProtectionType1="ProtectNone"
      ProtectionType2="ProtectNone"
      Charge=150
      ArmorAbsorption=100
      bIsAnArmor=True
      AbsorptionPriority=10
      MaxDesireability=3.000000
      PickupSound=Sound'UTronMedia1.SFX.SFXcharge'
      ActivateSound=Sound'UTronMedia1.SFX.SFXblip'
      Icon=Texture'UnrealShare.Icons.I_ShieldBelt'
      bOwnerNoSee=True
      Mesh=LodMesh'Botpack.ShieldBeltMeshM'
      CollisionRadius=25.000000
      CollisionHeight=10.000000
}
