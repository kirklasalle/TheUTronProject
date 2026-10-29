//=============================================================================
// FlynnSelect.
//=============================================================================
class FlynnSelect extends SelectionDude;

#exec MESH IMPORT MESH=FlynnSelect ANIVFILE=MODELS\FlynnSelect_a.3d DATAFILE=MODELS\FlynnSelect_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=FlynnSelect X=0 Y=0 Z=0 YAW=64

#exec MESH SEQUENCE MESH=FlynnSelect SEQ=All                      STARTFRAME=0 NUMFRAMES=45
#exec MESH SEQUENCE MESH=FlynnSelect SEQ=Breath1                  STARTFRAME=0 NUMFRAMES=15
#exec MESH SEQUENCE MESH=FlynnSelect SEQ=Breath2                  STARTFRAME=15 NUMFRAMES=15
#exec MESH SEQUENCE MESH=FlynnSelect SEQ=Breath3                  STARTFRAME=30 NUMFRAMES=15

#exec MESHMAP NEW   MESHMAP=FlynnSelect MESH=FlynnSelect
#exec MESHMAP SCALE MESHMAP=FlynnSelect X=0.1 Y=0.1 Z=0.2

defaultproperties
{
}
