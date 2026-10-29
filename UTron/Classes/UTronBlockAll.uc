//-----------------------------------------------------------
// many of these are used to make up the collision for rings
//-----------------------------------------------------------
class UTronBlockAll extends BlockAll;

var Rings MyRing;		// the ring to which this blockall is attached

// if this block all takes damage, pass the take damage call up to the ring actor

function TakeDamage( int NDamage, Pawn instigatedBy, Vector hitlocation,
						Vector momentum, name damageType) {
	if (MyRing!=none) {
		MyRing.TakeDamage(NDamage, instigatedBy, hitlocation, momentum, damageType);
	}
}

function touch(actor other)
{
	if (other.isa('DiscFlying') || other.isa('JaiLaiBall'))
	{
		MyRing.Health-=projectile(other).damage;
		if (MyRing.Health<=0)
			MyRing.DestroyRing();
	}
	if (other.isa('JaiLaiBall'))
	{
		JaiLaiBall(other).PlaySound(JaiLaiBall(other).MiscSound, SLOT_Misc, 2.0);
		other.destroy();
	}
}

defaultproperties
{
      MyRing=None
      bStatic=False
}
