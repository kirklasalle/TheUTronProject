//=====================================================================
//  Class:  UTron.MPLP
//  Parent: UTron.UTronTournamentWeapon
//
//  This is a UTron Project uscript class created and 
//  developed by in whole or part by KennyLives, ZedSquared
//  and LedZep 
//  Some code has been donated by community coders and
//  integrated by the UTron team coders - Thank you for all the help
// ====================================================================
//  Man Portable Logic Probe -Warrior Elite Weapon
// ====================================================================
class MPLP extends UTronTournamentweapon;

#exec MESH IMPORT MESH=mplpm ANIVFILE=MODELS\mplpm_a.3d DATAFILE=MODELS\mplpm_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=mplpm X=-125 Y=-85 Z=85 YAW=-64 ROLL=-10

#exec MESH SEQUENCE MESH=mplpm SEQ=All                      STARTFRAME=0 NUMFRAMES=30
#exec MESH SEQUENCE MESH=mplpm SEQ=still                    STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=mplpm SEQ=idle                     STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=mplpm SEQ=sway                     STARTFRAME=1 NUMFRAMES=3
#exec MESH SEQUENCE MESH=mplpm SEQ=select                   STARTFRAME=4 NUMFRAMES=10
#exec MESH SEQUENCE MESH=mplpm SEQ=fire                     STARTFRAME=14 NUMFRAMES=6
#exec MESH SEQUENCE MESH=mplpm SEQ=down                     STARTFRAME=20 NUMFRAMES=10

#exec MESHMAP NEW   MESHMAP=mplpm MESH=mplpm
#exec MESHMAP SCALE MESHMAP=mplpm X=0.1 Y=0.1 Z=0.2

#exec texture IMPORT NAME=Jmplp_01 FILE=Textures\mplp_01.PCX GROUP=Skins FLAGS=2     //Material #3

#exec MESHMAP SETTEXTURE MESHMAP=mplpm NUM=1 TEXTURE=Jmplp_01

// now import again but scale it differently for pickup view mesh

#exec MESH IMPORT MESH=mplpPkupm ANIVFILE=MODELS\mplpm_a.3d DATAFILE=MODELS\mplpm_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=mplpPkupm X=0 Y=0 Z=0 YAW=-64

#exec MESH SEQUENCE MESH=mplpPkupm SEQ=All                      STARTFRAME=0 NUMFRAMES=30
#exec MESHMAP NEW   MESHMAP=mplpPkupm MESH=mplpm
#exec MESHMAP SCALE MESHMAP=mplpPkupm X=0.15 Y=0.11 Z=0.15
#exec MESHMAP SETTEXTURE MESHMAP=mplpPkupm NUM=1 TEXTURE=Jmplp_01



var int boltindex, powerlevel;
var bool BoltsAway, guardmode;
var() int spacing;
simulated function PlayFiring()
{
     PlayAnim( 'Fire', 0.3 , 0.05 );
     PlayOwnedSound(class'Razor2'.Default.SpawnSound, SLOT_None,4.2);
}

simulated function PlayAltFiring()
{
     PlayAnim('Fire', 0.4 ,0.05);
     PlayOwnedSound(class'Razor2Alt'.Default.SpawnSound, SLOT_None,4.2);
}


function AltFire( float Value )
{
  local Vector Start, start2, X,Y,Z;
     local Pawn PawnOwner;
     local projectile p;
     local int i;
     pawnowner = pawn(owner);

     if ( AmmoType == None )
     {
          // ammocheck
          GiveAmmo(Pawn(Owner));
     }
     if (AmmoType.UseAmmo(1))
     {
          GotoState('AltFiring');
          bCanClientFire = true;
          bPointing=True;
          //Pawn(Owner).PlayRecoil(FiringSpeed);
          ClientAltFire(Value);
          // inlined some of projectilefire() here so that we can spawn several projectiles at once
          Owner.MakeNoise(PawnOwner.SoundDampening);
          GetAxes(PawnOwner.ViewRotation,X,Y,Z);
          Start = Owner.Location + CalcDrawOffset() + FireOffset.X * X + FireOffset.Y * Y + FireOffset.Z * Z;
          AdjustedAim = PawnOwner.AdjustAim(AltProjectileSpeed, Start, AimError, True, bWarnTarget);
          for(i=0;i<powerlevel;i++)
             {
               start2=start - 20*vrand();
               p = Spawn(AltProjectileClass,self,, Start2,AdjustedAim);
               if(! ammotype.Useammo(1)) i = powerlevel;
              }
          BoltsAway=true;
     }

}


function Fire( float Value )
{
     local projectile p;
     local Vector Start, start2, X,Y,Z,starttrace, endtrace, hitlocation,hitnormal;
     local Pawn PawnOwner;
     local actor targetedactor;
     local rotator newAdjustedAim;
    
     pawnowner=pawn(owner);
     if ( (AmmoType == None) && (AmmoName != None) )
     {
          // ammocheck
          GiveAmmo(Pawn(Owner));
     }
     if ( AmmoType.UseAmmo(1))
     {
          GotoState('NormalFire');
          bPointing=True;
          bCanClientFire = true;
          ClientFire(Value);
          // inlined some of projectilefire() here so that we can assign owner properly
          Owner.MakeNoise(PawnOwner.SoundDampening);
          GetAxes(PawnOwner.ViewRotation,X,Y,Z);
          Start = Owner.Location + CalcDrawOffset() + FireOffset.X * X + FireOffset.Y * Y + FireOffset.Z * Z;
          AdjustedAim = PawnOwner.AdjustAim(ProjectileSpeed, Start, AimError, true, bWarnTarget);
      
      	StartTrace = Pawn(Owner).Location + CalcDrawOffset();
        EndTrace = StartTrace + vector(Pawn(Owner).ViewRotation) * 2000;
	    TargetedActor = Trace(HitLocation, HitNormal, EndTrace, StartTrace, True);
        if(vsize(hitlocation) == 0 ) hitlocation = endtrace;
        newAdjustedAim = rotator(hitlocation -(start + spacing*Y));
        p = Spawn(ProjectileClass,self,, (Start + spacing * Y), newAdjustedAim);
        newAdjustedAim = rotator(hitlocation -(start - spacing*Y));
        p = Spawn(ProjectileClass,self,, (Start - spacing*Y), newAdjustedAim);
        mplpproj(p).bSecondProj=true;
        return;  
        // need to sort out ammo reduction properly and maybe add mux support to
        // fire modes ( and overclocker too )
     }

}





function bool HandlePickupQuery( inventory Item )
{
     if ( Item.IsA('MPLPbooster') )
     {
          AmmoType.AddAmmo(AmmoType.MaxAmmo);
          Pawn(Owner).ClientMessage(Item.PickupMessage, 'Pickup');
          Item.PlaySound (PickupSound);
          if ( PowerLevel<10 )
          {
              // PowerUpSound = Item.ActivateSound();
               if ( Pawn(Owner).Weapon == self )
               {
                    PowerLevel++;

               }
               else if ( (Pawn(Owner).Weapon != Self) && !Pawn(Owner).bNeverSwitchOnPickup )
               {
                    Pawn(Owner).Weapon.PutDown();
                    Pawn(Owner).PendingWeapon = self;
                    //GotoState('PowerUp', 'Waiting');
               }
               else PowerLevel++;
          }
          Item.SetRespawn();
          return true;
     }
     else
     if (Item.IsA('MPLPGuardmode'))
       {
        /* this doesn't work... why?if (  AltProjectileClass == class'MPLPGuardbolt') AltProjectileclass=class'AltMPLPbolt';
        else  altprojectileclass = class'MPLPGuardBolt'; */
        if(!guardmode)
        {
          Guardmode=true;
          altprojectileclass=class'MPLPGuardbolt';
        }
        else
        {
          guardmode=false;
          altprojectileclass=class'AltMPLPBolt';
        }

        return true;
       }
     else
          return Super.HandlePickupQuery(Item);
}

defaultproperties
{
      boltindex=0
      PowerLevel=1
      BoltsAway=False
      guardmode=False
      Spacing=30
      FireAdjust=0.000000
      AmmoName=Class'Botpack.SuperShockCore'
      PickupAmmoCount=40
      bAltWarnTarget=True
      FireOffset=(X=5.500000,Y=-1.000000,Z=-2.500000)
      ProjectileClass=Class'UTron.MPLPproj'
      AltProjectileClass=Class'UTron.AltMPLPBolt'
      AltProjectileSpeed=500.000000
      SelectSound=Sound'UTronMedia1.SFX.SFXGeneric19'
      DeathMessage="%k electrified %o with the %w."
      AutoSwitchPriority=6
      InventoryGroup=2
      PickupMessage="You found a Man Portable Logic Probe."
      ItemName="MPLP"
      PlayerViewOffset=(X=1.000000,Y=-1.000000,Z=-2.500000)
      PlayerViewMesh=LodMesh'UTron.mplpm'
      PlayerViewScale=0.090000
      PickupViewMesh=LodMesh'UTron.mplpPkupm'
      ThirdPersonMesh=LodMesh'UTron.mplpm'
      StatusIcon=Texture'UTronHUD.Icons.hud_ico_MPLP'
      Mesh=LodMesh'UTron.mplpm'
}
