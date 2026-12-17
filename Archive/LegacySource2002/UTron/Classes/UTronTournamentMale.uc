// ====================================================================
//  Class:  UTron.UTronTournamentMale
//  Parent: Botpack.TournamentMale
//
//  This is a UTron Project uscript class created and 
//  developed by in whole or part by KennyLives, ZedSquared
//  and LedZep 
//  Some code has been donated by community coders and
//  integrated by the UTron team coders - Thank you for all the help
// ====================================================================
//  UTronTournamentMale - class for UTron pawns customizations
// ====================================================================

class UTronTournamentMale extends UTronTournamentPlayer
            config(UTronUser)
            abstract;


#exec OBJ LOAD FILE=..\Sounds\UTronVoice.uax //PACKAGE=UTronVoice
#exec OBJ LOAD FILE=..\Sounds\UTronMedia1.uax //PACKAGE=UTronMedia



var class<UTronCriticalEventPlus> TimeMessageClass;
var mesh PMesh;
var bool bLockView;

/*
replication
{
    // Things the server should send to the client.
    unreliable if( Role==ROLE_Authority )
        UTronTimeMessage;
    reliable if ( Role == ROLE_Authority )
        PlayWinMessage;


}

function postbeginplay()
{
    super.postbeginplay();

    if(level.game.IsA('UTronDMLC') || level.game.Isa('UTronTeamLC') )
        SummonLightCycle();


}
*/


function UpdateRotation(float DeltaTime, float maxPitch)
{
  if(bLockView) return;
  else super.UpdateRotation(deltatime,maxpitch);
}

function TimeMessage(int Num)
{
    if ( TimeMessageClass == None )
        TimeMessageClass = class<UTronCriticalEventPlus>(DynamicLoadObject("UTronTimeMessage", class'Class'));
    ReceiveLocalizedMessage( TimeMessageClass, 16 - Num );
}

function PlayWinMessage(bool bWinner)
{
    local sound Announcement;

    if ( bWinner )
        Announcement = Sound(DynamicLoadObject("UTronMedia1.MCP.MCPDiesPlaying", class'Sound'));
    else
        Announcement = Sound(DynamicLoadObject("UTronMedia1.MCP.MCPEolHigh", class'Sound'));

    ClientPlaySound(Announcement, true, true);
}



function EndSpree(PlayerReplicationInfo Killer, PlayerReplicationInfo Other)
{
    if ( (Killer == Other) || (Killer == None) )
        ReceiveLocalizedMessage( class'UTronKillingSpree', 1, None, Other );
    else
        ReceiveLocalizedMessage( class'UTronKillingSpree', 0, Other, Killer );
}

//===========================================
//Hack to integrate the digi effect for death

function PlayHit(float Damage, vector HitLocation, name damageType, vector Momentum)
{
	local float rnd;
	local Bubble1 bub;
	local bool bServerGuessWeapon;
	local class<DamageType> DamageClass;
	local vector BloodOffset, Mo;
	local int iDam, i;

	if ( (Damage <= 0) && (ReducedDamageType != 'All') )
		return;
		
	for (i = 0; i < FMin(Damage,30); i += 2)
	Spawn(class'DIGHitSpark',,,HitLocation);

	//DamageClass = class(damageType);
	if ( ReducedDamageType != 'All' ) //spawn some spark
	{
		if (damageType == 'Drowned')
		{
			bub = spawn(class 'Bubble1',,, Location 
				+ 0.7 * CollisionRadius * vector(ViewRotation) + 0.3 * EyeHeight * vect(0,0,1));
			if (bub != None)
				bub.DrawScale = FRand()*0.06+0.04; 
		}
		else if ( (damageType != 'Burned') && (damageType != 'Corroded') 
					&& (damageType != 'Fell') )
		{
			BloodOffset = 0.2 * CollisionRadius * Normal(HitLocation - Location);
			BloodOffset.Z = BloodOffset.Z * 0.5;
			if ( (DamageType == 'shot') || (DamageType == 'decapitated') || (DamageType == 'shredded') )
			{
				Mo = Momentum;
				if ( Mo.Z > 0 )
					Mo.Z *= 0.5;
				spawn(class 'DIGHitSpark',self,,hitLocation + BloodOffset, rotator(Mo));
			}
			else
				spawn(class 'DIGSpark',self,,hitLocation + BloodOffset);
		}
	}	

	rnd = FClamp(Damage, 20, 60);
	if ( damageType == 'Burned' )
		ClientFlash( -0.009375 * rnd, rnd * vect(16.41, 11.719, 4.6875));
	else if ( damageType == 'Corroded' )
		ClientFlash( -0.01171875 * rnd, rnd * vect(9.375, 14.0625, 4.6875));
	else if ( damageType == 'Drowned' )
		ClientFlash(-0.390, vect(312.5,468.75,468.75));
	else 
		ClientFlash( -0.019 * rnd, rnd * vect(26.5, 4.5, 4.5));

	ShakeView(0.15 + 0.005 * Damage, Damage * 30, 0.3 * Damage); 
	PlayTakeHitSound(Damage, damageType, 1);
	bServerGuessWeapon = ( ((Weapon != None) && Weapon.bPointing) || (GetAnimGroup(AnimSequence) == 'Dodge') );
	iDam = Clamp(Damage,0,200);
	ClientPlayTakeHit(hitLocation - Location, iDam, bServerGuessWeapon ); 
	if ( !bServerGuessWeapon 
		&& ((Level.NetMode == NM_DedicatedServer) || (Level.NetMode == NM_ListenServer)) )
	{
		Enable('AnimEnd');
		BaseEyeHeight = Default.BaseEyeHeight;
		bAnimTransition = true;
		PlayTakeHit(0.1, hitLocation, Damage);
	}
}
/////////////////////////////////////////////////////////////////////////////////////////////
function PlayDeathHit(float Damage, vector HitLocation, name damageType, vector Momentum)
{
	local Bubble1 bub;
	local vector Mo;

	if ( Region.Zone.bDestructive && (Region.Zone.ExitActor != None) )
		Spawn(Region.Zone.ExitActor);
	if (HeadRegion.Zone.bWaterZone)
	{
		bub = spawn(class 'Bubble1',,, Location 
			+ 0.3 * CollisionRadius * vector(Rotation) + 0.8 * EyeHeight * vect(0,0,1));
		if (bub != None)
			bub.DrawScale = FRand()*0.08+0.03; 
		bub = spawn(class 'Bubble1',,, Location 
			+ 0.2 * CollisionRadius * VRand() + 0.7 * EyeHeight * vect(0,0,1));
		if (bub != None)
			bub.DrawScale = FRand()*0.08+0.03; 
		bub = spawn(class 'Bubble1',,, Location 
			+ 0.3 * CollisionRadius * VRand() + 0.6 * EyeHeight * vect(0,0,1));
		if (bub != None)
			bub.DrawScale = FRand()*0.08+0.03; 
	}

	if ( (!Level.bDropDetail || (FRand() < 0.67))
			&& ((DamageType == 'shot') || (DamageType == 'decapitated') || (DamageType == 'shredded')) )
	{
		Mo = Momentum;
		if ( Mo.Z > 0 )
			Mo.Z *= 0.5;
		spawn(class 'DIGHitSpark',self,,hitLocation, rotator(Mo));
	}
	else if ( (damageType != 'Drowned') && (damageType != 'Corroded') )
		spawn(class 'DIGSpark',self,'', hitLocation);
}


//========================================================
// will fix soon...   FIXME
//========================================================
function PlayDying(name DamageType, vector HitLoc)
{
    BaseEyeHeight = Default.BaseEyeHeight;
    PlayDyingSound();

    if ( DamageType == 'Suicided' )
    {
        PlayAnim('Dead8',, 0.1);
        return;
    }

    // check for head hit
    if ( (DamageType == 'Decapitated') && !class'GameInfo'.Default.bVeryLowGore )
    {
        PlayDecap();
        return;
    }

    if ( FRand() < 0.15 )
    {
        PlayAnim('Dead2',,0.1);
        return;
    }

    // check for big hit
    if ( (Velocity.Z > 250) && (FRand() < 0.75) )
    {
        if ( FRand() < 0.5 )
            PlayAnim('Dead1',,0.1);
        else
            PlayAnim('Dead11',, 0.1);
        return;
    }

    // check for repeater death
    if ( (Health > -10) && ((DamageType == 'shot') || (DamageType == 'zapped')) )
    {
        PlayAnim('Dead9',, 0.1);
        return;
    }

    if ( (HitLoc.Z - Location.Z > 0.7 * CollisionHeight) && !class'GameInfo'.Default.bVeryLowGore )
    {
        if ( FRand() < 0.5 )
            PlayDecap();
        else
            PlayAnim('Dead7',, 0.1);
        return;
    }

    if ( Region.Zone.bWaterZone || (FRand() < 0.5) ) //then hit in front or back
        PlayAnim('Dead3',, 0.1);
    else
        PlayAnim('Dead8',, 0.1);
}

function PlayDecap()
{
    local carcass carc;

    PlayAnim('Dead4',, 0.1);
    if ( Level.NetMode != NM_Client )
    {
        carc = Spawn(class 'UT_HeadMale',,, Location + CollisionHeight * vect(0,0,0.8), Rotation + rot(3000,0,16384) );
        if (carc != None)
        {
            carc.Initfor(self);
            carc.Velocity = Velocity + VSize(Velocity) * VRand();
            carc.Velocity.Z = FMax(carc.Velocity.Z, Velocity.Z);
        }
    }
}

function PlayGutHit(float tweentime)
{
    if ( (AnimSequence == 'GutHit') || (AnimSequence == 'Dead2') )
    {
        if (FRand() < 0.5)
            TweenAnim('LeftHit', tweentime);
        else
            TweenAnim('RightHit', tweentime);
    }
    else if ( FRand() < 0.6 )
        TweenAnim('GutHit', tweentime);
    else
        TweenAnim('Dead8', tweentime);

}

function PlayHeadHit(float tweentime)
{
    if ( (AnimSequence == 'HeadHit') || (AnimSequence == 'Dead7') )
        TweenAnim('GutHit', tweentime);
    else if ( FRand() < 0.6 )
        TweenAnim('HeadHit', tweentime);
    else
        TweenAnim('Dead7', tweentime);
}

function PlayLeftHit(float tweentime)
{
    if ( (AnimSequence == 'LeftHit') || (AnimSequence == 'Dead9') )
        TweenAnim('GutHit', tweentime);
    else if ( FRand() < 0.6 )
        TweenAnim('LeftHit', tweentime);
    else
        TweenAnim('Dead9', tweentime);
}

function PlayRightHit(float tweentime)
{
    if ( (AnimSequence == 'RightHit') || (AnimSequence == 'Dead1') )
        TweenAnim('GutHit', tweentime);
    else if ( FRand() < 0.6 )
        TweenAnim('RightHit', tweentime);
    else
        TweenAnim('Dead1', tweentime);
}



//=======================================================

defaultproperties
{
      TimeMessageClass=None
      PMesh=None
      bLockView=False
}
