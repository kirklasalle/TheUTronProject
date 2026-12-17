// ====================================================================
//  UTron.SarkSelect
// ====================================================================
class SarkSelect extends SelectionDude;

#exec MESH IMPORT MESH=SarkSelect ANIVFILE=MODELS\SarkSelect_a.3d DATAFILE=MODELS\SarkSelect_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=SarkSelect X=0 Y=0 Z=0 YAW=64
#exec MESH SEQUENCE MESH=SarkSelect SEQ=All     STARTFRAME=0  NUMFRAMES=45
#exec MESH SEQUENCE MESH=SarkSelect SEQ=Breath1 STARTFRAME=0  NUMFRAMES=15
#exec MESH SEQUENCE MESH=SarkSelect SEQ=Breath2 STARTFRAME=15 NUMFRAMES=15
#exec MESH SEQUENCE MESH=SarkSelect SEQ=Breath3 STARTFRAME=30 NUMFRAMES=15
#exec MESHMAP NEW MESHMAP=SarkSelect MESH=SarkSelect
#exec MESHMAP SCALE MESHMAP=SarkSelect X=0.1 Y=0.1 Z=0.2

defaultproperties
{
    Mesh=LodMesh'UTron.SarkSelect'
}
