//-----------------------------------------------------------
//
//-----------------------------------------------------------
class type1 extends tile;
var float searchrad,charge;



 function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation,
                              Vector momentum, name damageType)
{
   if(!bInvulnerable) charge=charge + damage;

}

function tick(float deltatime)
{
    local diffuser nearby;
    if(charge >0.001)
     {

       foreach RadiusActors(   class 'diffuser', Nearby ,SearchRad)
        {
          if( Nearby != self )
          {
           nearby.charge=nearby.charge+(charge/90);
          }
        }

        charge=charge - charge/9 ;
        scaleglow=charge*10;
     }
}

defaultproperties
{
      searchrad=120.000000
      Charge=0.000000
      ScaleGlow=0.000000
}
