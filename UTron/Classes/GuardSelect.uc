// ====================================================================
//  UTron.GuardSelect
// ====================================================================
class GuardSelect extends SelectionDude;

#exec MESH IMPORT MESH=GuardSelect ANIVFILE=MODELS\GuardSelect_a.3d DATAFILE=MODELS\GuardSelect_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=GuardSelect X=0 Y=0 Z=0 YAW=64
#exec MESH SEQUENCE MESH=GuardSelect SEQ=All     STARTFRAME=0  NUMFRAMES=60
#exec MESH SEQUENCE MESH=GuardSelect SEQ=Breath1 STARTFRAME=0  NUMFRAMES=20
#exec MESH SEQUENCE MESH=GuardSelect SEQ=Breath2 STARTFRAME=20 NUMFRAMES=20
#exec MESH SEQUENCE MESH=GuardSelect SEQ=Breath3 STARTFRAME=40 NUMFRAMES=20
#exec MESHMAP NEW MESHMAP=GuardSelect MESH=GuardSelect
#exec MESHMAP SCALE MESHMAP=GuardSelect X=0.1 Y=0.1 Z=0.2

defaultproperties
{
    Mesh=LodMesh'UTron.GuardSelect'
}
