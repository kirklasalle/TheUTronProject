// ====================================================================
//  Class:  UTron.UTronMaleBotPlus
//  Parent: UTron.UTronBot
//
//			-=ViRTUAL INTERACTiVE=-
//  This is a uscript class created for the UTron Project. Some code
//  has been added to or donated by community coders and integrated
//  by the UTron team coders - KennyLives, Malaclyps, LedZep
//
//  Special Thanks to -
//  Mr. Self Destruct, Dalai, POSTaL, SPencer(mb10), PlanetUnreal and
//  community Unreal sites, Chimeric, BeyondUnreal, Numerous forums and more...
//
//  Thank you for all the help
//
// ====================================================================
//  UTronMaleBotPlus - Child class for most UTron Bots
// ====================================================================
class UTronMaleBotPlus extends UTronBot;

#exec OBJ LOAD FILE=..\Sounds\UTronVoice.uax PACKAGE=UTronMedia
#exec OBJ LOAD FILE=..\Sounds\UTronMedia1.uax //PACKAGE=UTronMedia

function PlayHit(float Damage, vector HitLocation, name damageType, vector Momentum)
{
    local int i;

    for (i = 0; i < FMin(Damage,30); i += 2)
    Spawn(class'DIGHitSpark',,,HitLocation);

    super.PlayHit(damage, hitlocation, damagetype, momentum);
}

//==============================================
Function PlayBlocking()
{
	TweenAnim('Blocksm', 0.5);
}
//==============================================
// TODO-   ????
// Add animation calls for powerfull hits. When a hit causes the damage
// to be greater then xxx amount, call 'thisAni' and use client camera
// function from pawn gibbed damagetype for the playerview.
// then return pawn and camera to a ready 'state'.  Test this to try and create
// a 'knocked off your feet' effect. We have standard death hit animations
// where the player falls to the ground and we'll use these animations.
// of course when a player dies, the player is derezed instantly.
//
// One problem- we don't have the player animation showing pawn getting
// off the ground 8) maybe use a spawn effect and "spawn" player into
// the crouching animation in the interem. ???
// Also, loop crouch animation until a key or mouse movement is detected. ???
// create method using using rand()/switch for "knock down hit" animation slection
// -----------------------------------------------------------------------------
// Again with code from Blood Crusade source release. see below
// This code was used with permission from Mr. self Destruct. It was used to aid
// in specific DeadlyDisc hits
//
// (most references adapted for UTron but, generally the code has been kept
// intact from it's original source)  ~read and learn 8)
//=============================================
/*
// Override TakeDamage() to allow blocking and make head shots deal double damage
function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation,
            Vector momentum, name damageType)
{
  local int HitAngle;
  local float HitHeight;
  local vector SparkOffset;
  local pawn p;
  local Weapon W;

  //W = PawnOwner.Weapon;
  // Determine hit height and angle (for locational damage purposes)
  HitHeight = HitLocation.Z - Location.Z;
  HitAngle = (Rotation.Yaw - rotator(HitLocation - Location).Yaw) & 65535;
  BroadcastMessage("HitHeight: "$HitHeight$", HitAngle: "$HitAngle$", Rotation: "$Rotation);
   Hit angle
  if ((HitAngle < 12000 && HitAngle > 0) || (HitAngle > 53535 && HitAngle < 65535))
  {
    BroadcastMessage("Frontal hit");
     if damage dealt by melee weapon & we're using a melee weapon...
    if (DamageType == 'melee' && self.Weapon.bMeleeWeapon)
    if(w.isa('deadlydisc') )//( PawnOwner.Weapon != none ) && (PawnOwner.Weapon('DeadlyDisc'))
    {

      // If we're blocking
      if (w.IsInState('Blocking') )
      {
        // Stop the damage and spawn some sparks for effect
        Damage = 0;
        SparkOffset = 0.2 * CollisionRadius * Normal(HitLocation - Location);
        SparkOffset.Z = SparkOffset.Z * 0.5;
        Spawn(Class'UnrealShare.SmallSpark', self,, HitLocation + SparkOffset);
        BroadcastMessage("Blocked!");
      }

    }
  }
  else if ((HitAngle < 44768 && HitAngle > 20768))
    BroadcastMessage("Rear hit");
  else BroadcastMessage("Side hit");

  // Hit height
  if (HitHeight > 0.64 * CollisionHeight)
  {
    BroadcastMessage("Head Sector fatal damage");
    Damage += Damage;
    ShakeView(0.4, 60, 20);
    // Adapted Head shot special handling (e.g. spawning a split skull
    //animation/effect as in the case of Sark) is triggered by the decapitated damage type
    if (Damage > Health + 5)
      damageType = 'decapitated';
  }
  else if (HitHeight < -(0.25 * CollisionHeight))
  {
    // Make leg shots slow the player down
    BroadcastMessage("Leg hit");
    if (Physics == PHYS_Walking)
    {
      Velocity *= 0.1;
      Acceleration *= 0.2;
    }
  }
  else BroadcastMessage("Body hit");

  if (HitHeight < -(0.25 * CollisionHeight))
  	BroadcastMessage("Body hit");

   Call normal TakeDamage()
  Super.TakeDamage(Damage, instigatedBy, hitlocation, momentum, damageType);
}
 */

defaultproperties
{
      drown=Sound'UTronMedia.UTronMale1.TM0drown'
      breathagain=Sound'UTronMedia.UTronMale1.TM0upforair'
      HitSound3=Sound'UTronMedia.SFX.SFXHitplayer'
      HitSound4=Sound'UTronMedia.SFX.SFXHitplayer'
      Deaths(0)=Sound'UTronMedia1.SFX.SFXde-rez'
      Deaths(1)=Sound'UTronMedia.UTronMale1.TM0derez'
      Deaths(2)=Sound'UTronMedia.UTronMale1.TM0derez2'
      Deaths(3)=Sound'UTronMedia.UTronMale1.TM0derez4'
      Deaths(4)=Sound'UTronMedia.UTronMale1.TM0derez4'
      Deaths(5)=Sound'UTronMedia.UTronMale1.TM0derez5'
      GaspSound=Sound'UTronMedia.UTronMale1.TM0upforair2'
      UWHit1=Sound'UTronMedia.SFX.SFXHitplayer'
      UWHit2=Sound'UTronMedia.SFX.SFXHitplayer'
      JumpSound=Sound'UTronMedia.UTronMale1.TM0jump'
      Health=256
      HitSound1=Sound'UTronMedia.Disc.DSCthrow3'
      HitSound2=Sound'UTronMedia.Disc.DSCthrow3'
      Die=Sound'UTronMedia.SFX.SFXDerez7'
}
