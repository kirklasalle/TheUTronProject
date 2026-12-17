//-----------------------------------------------------------
// sets all tiles to spinout state
//-----------------------------------------------------------
class exploder extends tile;

function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation,
                              Vector momentum, name damageType)
{
 local tile atile ;
 foreach AllActors( class 'tile', atile)
   {
    if(!(atile.isa('exploder')))
            if(!atile.bNoExplode) atile.gotostate('spinout');
   }
   scaleglow=2;
}

function tick(float deltatime)
{
  if(scaleglow > default.scaleglow) scaleglow=scaleglow - 0.05;
}

defaultproperties
{
      ScaleGlow=0.750000
}
