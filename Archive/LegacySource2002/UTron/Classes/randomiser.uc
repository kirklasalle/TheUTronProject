//-----------------------------------------------------------
//   sets all tiles to a random state when shot
//-----------------------------------------------------------
class randomiser extends tile;

 var vector avec;

 function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation, 
                              Vector momentum, name damageType)
{
 local actor tile ;
 foreach AllActors( class 'actor', tile, event)
   {
     if(frand()<0.5 )
      if(!tile.isinstate('alive')) tile.gotostate('alive');
            // turn off live tiles by calling takedamage so state machine doesn't break
   }
   scaleglow=2;
}

function tick(float deltatime)
{
  if(scaleglow > 0.5) scaleglow=scaleglow - 0.05;
}

defaultproperties
{
      avec=(X=0.000000,Y=0.000000,Z=0.000000)
}
