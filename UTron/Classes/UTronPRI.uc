//-----------------------------------------------------------
//
//-----------------------------------------------------------
class UTRonPRI extends PlayerReplicationInfo;

// UTronPlayer class number
var int UTronClass;

replication 
{
  // Things server should send to the client
  reliable if( Role == ROLE_Authority)
    UTronClass;
}

defaultproperties
{
      UTronClass=1
}
