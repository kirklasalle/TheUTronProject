//-----------------------------------------------------------
// Mutator to award points for damage done to enemy in utron arcade games
//-----------------------------------------------------------
class UTronDamageScore extends Mutator;

function MutatorTakeDamage( out int ActualDamage, Pawn Victim, Pawn InstigatedBy, out Vector HitLocation,
                        out Vector Momentum, name DamageType)
{
//log("###########################################################damage mut called");
    if (Victim != None && InstigatedBy != None && Victim != InstigatedBy)
    {
        if (UTronArcadeGame(Level.Game) != None)
        {
            if (Victim.Health > ActualDamage)
                UTronArcadeGame(Level.Game).scorepoints(InstigatedBy, ActualDamage);
            else
                UTronArcadeGame(Level.Game).scorepoints(InstigatedBy, Max(0, Victim.Health));
        }
        else if (InstigatedBy.PlayerReplicationInfo != None)
        {
            InstigatedBy.PlayerReplicationInfo.Score += ActualDamage;
        }
    }
    if ( NextDamageMutator != None )
        NextDamageMutator.MutatorTakeDamage( ActualDamage, Victim, InstigatedBy, HitLocation, Momentum, DamageType );
}

function prebeginplay()
{
 // log("############################################################################mutator " $self $"attempting to register");
  level.Game.registerdamagemutator(self);
}

defaultproperties
{
}
