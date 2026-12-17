// ====================================================================
//  Class:  UTron.Rings
//  Parent: Engine.Decoration
//
//  <Enter a description here>
// ====================================================================

class Rings extends Decoration;

var() int Health;

// radius of this ring
var() float RingRadius;

// the size of the individual block alls making up the ring
var() float BlockAllRadius;		// determines the width of the ring
var() float BlockAllHeight;

// how many blockalls to use for this ring, a higher number will give more accurate collision
var() int numBlockAlls;

// for debugging
var() bool bShowBlockAlls;

// sound effects
var() sound RingDestroyedSound;

// set up the block alls that handle collision for this ring
function BeginPlay() {
	local int i;
	local rotator r;
	local UTronBlockAll b;
	local vector position;

	Super.BeginPlay();

	// spawn blockalls in a ring
	log(self$"Spawning blockalls");
	for (i=0;i<numBlockAlls;i++) {
		log(self$"Spawning blockall["$i$"]");
	  r.Yaw = ( 65535 / numBlockAlls ) * i;
	  position = Location + vector(r) * RingRadius;
	  b=spawn (class'UTronBlockAll',,'', position);
	  if (b!=none) {
		  b.SetCollisionSize(BlockAllRadius, BlockAllHeight);
		  b.MyRing=self;
		  b.SetBase(self);
		  b.bHidden=!bShowBlockAlls;
		} else {
			log(self$" error, couldn't create blockall "$i);
		}
	}
}

// destroys this ring (removes all the blockall collision elements for this ring)
function DestroyRing() 
{
	local UTronBlockAll b;
	local effects f;
	
	PlaySound(RingDestroyedSound);

	foreach AllActors(class'UTronBlockAll', b) 
	{
		if (b.MyRing==self)
		{
			f = Spawn(class'RingExplosion',,,b.location);
			f.drawscale *= RingRadius / 250.00000;//450.00000;
			b.destroy();
		}
	}

	destroy();
}

// TakeDamage usually called from one of the blockalls making up this ring
function TakeDamage( int NDamage, Pawn instigatedBy, Vector hitlocation, Vector momentum, name damageType) 
{
	Health-=NDamage;

	if (Health<=0)
		DestroyRing();
}

function touch(actor other)
{
	if (other.isa('DiscFlying') || other.isa('JaiLaiBall'))
	{
		Health-=projectile(other).damage;
		if (Health<=0)
			DestroyRing();
	}
	if (other.isa('JaiLaiBall'))
	{
		JaiLaiBall(other).PlaySound(JaiLaiBall(other).MiscSound, SLOT_Misc, 2.0);
		other.destroy();
	}
}

defaultproperties
{
      Health=5
      RingRadius=64.000000
      BlockAllRadius=32.000000
      BlockAllHeight=4.000000
      numBlockAlls=20
      bShowBlockAlls=False
      RingDestroyedSound=Sound'UTronMedia1.Jai-Lai.JAILAIRingderez'
      bStatic=False
      bCollideWorld=True
}
