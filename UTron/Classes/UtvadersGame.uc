//-----------------------------------------------------------
//
//-----------------------------------------------------------
class UtvadersGame extends UtronArcadeGame;


 function bool shouldrespawn(actor other)
{
 return(false);     // to prevent goodies dropped by saucer from respawn
}


function bool RestartPlayer( pawn aPlayer )
{
 local Central_Scrutiniser C;
 local bool startfound;
 log("* vadergame* calling super.restartplayer");
 startfound=super.RestartPlayer(aplayer);
 log("* vadergame*  foundstart= "$startfound);
 if(!startfound) return(false);
 if(APlayer.PlayerReStartState == aplayer.default.playerrestartstate) // i.e. this one is actually playing now
   {
     foreach allactors( class'central_scrutiniser',C)
        {
         log( " *vadergame*  looking for scrutinser... found"$C); 
        //if(C == none) return(false) ;
          if(C.timerrate ==0) C.Trigger(self,aplayer); // start off vaders if not already started
        
        }
   }
 return(startfound);
}

defaultproperties
{
      maxcombatants=1
}
