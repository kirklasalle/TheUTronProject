//-----------------------------------------------------------
//
//-----------------------------------------------------------
class datest expands DispersionAmmo;

simulated function touch(actor other)
{
  log("touched  " $other);
  super.touch(other);
}

simulated function ProcessTouch (Actor Other, vector HitLocation)
{
   log("processingtouch  " $other  $hitlocation);
   If (Other!=Instigator  && DispersionAmmo(Other)==None)
   {
      bExploded = ( Other.IsA('Pawn') && !Level.bHighDetailMode );
      if ( Role == ROLE_Authority )
         Other.TakeDamage( Damage, instigator, HitLocation, MomentumTransfer*Vector(Rotation), 'exploded');
      Explode(HitLocation, vect(0,0,1));
   }
}

defaultproperties
{
}
