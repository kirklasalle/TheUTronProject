//-----------------------------------------------------------
// Mutator to award points for damage done to enemy in utron arcade games
//-----------------------------------------------------------
class UTronDamageScore extends Mutator;

function MutatorTakeDamage( out int ActualDamage, Pawn Victim, Pawn InstigatedBy, out Vector HitLocation,
                        out Vector Momentum, name DamageType)
{
//log("###########################################################damage mut called");
    if(victim != none )
      if(level.game.isa('UTronArcadeGame'))
        {
         if(victim != instigatedby) // don't award points for self mutilation!
          if(victim.health > actualdamage )UTronArcadeGame(level.game).scorepoints(instigatedby,actualdamage);
            else UTronArcadeGame(level.game).scorepoints(instigatedby,victim.health);
        }
      else
        if(victim != instigatedby) instigatedby.PlayerReplicationInfo.Score +=actualdamage;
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
