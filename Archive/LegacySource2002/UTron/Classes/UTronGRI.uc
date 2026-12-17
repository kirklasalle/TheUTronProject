// Derive a new TournamentGameReplicationInfo class to replicate map cycle

class UTronGRI extends TournamentGameReplicationInfo;

var string Maps[32];

replication
{
  // Server broadcasts map cycle only once
  reliable if ((Role == ROLE_Authority) && bNetInitial)
    Maps;
}

// Override PostBeginPlay() to store map cycle
simulated function PostBeginPlay()
{
  local int Loop;
  local MapList myList;

  Super.PostBeginPlay();

  if (Level.NetMode == NM_Client)
    return;

  if (TournamentGameInfo(Level.Game).MapListType != None)
  {
    myList = Spawn(Level.Game.MapListType);
    for (Loop = 0; Loop < ArrayCount(myList.Maps); Loop++)
    {
      Maps[Loop] = myList.Maps[Loop];
      // Trim the .unr extension
      if (Right(Maps[Loop], 4) ~= ".unr")
        Maps[Loop] = Left(Maps[Loop], Len(Maps[Loop]) - 4);
    }
    myList.Destroy();
  }
}

defaultproperties
{
      Maps(0)=""
      Maps(1)=""
      Maps(2)=""
      Maps(3)=""
      Maps(4)=""
      Maps(5)=""
      Maps(6)=""
      Maps(7)=""
      Maps(8)=""
      Maps(9)=""
      Maps(10)=""
      Maps(11)=""
      Maps(12)=""
      Maps(13)=""
      Maps(14)=""
      Maps(15)=""
      Maps(16)=""
      Maps(17)=""
      Maps(18)=""
      Maps(19)=""
      Maps(20)=""
      Maps(21)=""
      Maps(22)=""
      Maps(23)=""
      Maps(24)=""
      Maps(25)=""
      Maps(26)=""
      Maps(27)=""
      Maps(28)=""
      Maps(29)=""
      Maps(30)=""
      Maps(31)=""
}
