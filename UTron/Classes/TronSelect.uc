//=============================================================================
// TronSelect.
//=============================================================================
class TronSelect extends SelectionDude;

#exec MESH IMPORT MESH=TronSelect ANIVFILE=MODELS\TronSelect_a.3d DATAFILE=MODELS\TronSelect_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=TronSelect X=0 Y=0 Z=0 LODSTYLE=12 YAW=64


#exec MESH SEQUENCE MESH=TronSelect SEQ=All                      STARTFRAME=0 NUMFRAMES=45
#exec MESH SEQUENCE MESH=TronSelect SEQ=Breath1                  STARTFRAME=0 NUMFRAMES=15
#exec MESH SEQUENCE MESH=TronSelect SEQ=Breath2                  STARTFRAME=15 NUMFRAMES=15
#exec MESH SEQUENCE MESH=TronSelect SEQ=Breath3                  STARTFRAME=30 NUMFRAMES=15


#exec MESHMAP SCALE MESHMAP=TronSelect X=0.1 Y=0.1 Z=0.2

defaultproperties
{
}
