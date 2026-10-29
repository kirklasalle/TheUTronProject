//-----------------------------------------------------------
//
//-----------------------------------------------------------
class votetile expands lifetile;



state alive
{

function Trigger( actor Other, pawn EventInstigator )
     {

          
          Count= Countlives();
          Count=count+1; //we include self in total for this rule
          if(count<4 || count ==5)
          GotoState('WaitDead');
          else gotostate('WaitAlive');
          other.untrigger(self, EventInstigator);
     }
}

state dead
{
 function Trigger( actor Other, pawn EventInstigator )
     {

          
          Count= Countlives();
          if(count<4 || count ==5)
          GotoState('WaitDead');
          else gotostate('WaitAlive');
          other.untrigger(self, EventInstigator);
     }

}

defaultproperties
{
}
