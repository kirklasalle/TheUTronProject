//-----------------------------------------------------------
// catch spawning projectiles and play the 'fire' sound
// Probably not the best way to go about it but....
//-----------------------------------------------------------
class ProjSpawnNotify extends SpawnNotify;

//#exec AUDIO IMPORT FILE="vadersnd\pish.wav" NAME="firesnd" GROUP=vaders

simulated event Actor SpawnNotification(Actor A)
{
  local projectile p;
  local DiscFlying df;

  if(a.instigator != none && a.instigator.isa('Tournamentplayer'))
     {
     // log(" playing fire sound for " $a $" inst is " $a.instigator);
      tournamentplayer(a.instigator).clientplaysound(Sound'Botpack.PulseGun.PulseFire',true,true);
     }

  if(a.isa('discflying'))
     {
       df=DiscFlying(a);
       df.speed=df.speed * 2;
       df.maxdv=df.maxdv * 2;
       df.homingdv=df.homingdv * 4;
       utronarcadegame(level.game).shots++;
     }
	return A;
}

defaultproperties
{
      ActorClass=Class'Engine.Projectile'
}
