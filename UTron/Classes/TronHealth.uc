//=============================================================================
// TronHealth.
//=============================================================================
class TronHealth expands TournamentHealth;

#exec MESH IMPORT MESH=TronHealth ANIVFILE=MODELS\TronHealth_a.3d DATAFILE=MODELS\TronHealth_d.3d X=0 Y=0 Z=0
#exec MESH LODPARAMS MESH=TronHealth STRENGTH=0.2
#exec MESH ORIGIN MESH=TronHealth X=0 Y=0 Z=0

#exec MESH SEQUENCE MESH=TronHealth SEQ=All                      STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=TronHealth SEQ=pickhealth               STARTFRAME=0 NUMFRAMES=1


#exec MESHMAP SCALE MESHMAP=TronHealth X=0.03 Y=0.03 Z=0.04

#exec TEXTURE IMPORT NAME=JTronHealth_01 FILE=Textures\TronHealth_01.PCX GROUP=Skins LODSET=2
#exec MESHMAP SETTEXTURE MESHMAP=TronHealth NUM=1 TEXTURE=JTronHealth_01

defaultproperties
{
     HealingAmount=60
     bSuperHeal=True
     PickupMessage="Refreshing UTron health"
     ItemName="TronHealthPack"
     RespawnTime=10.000000
     PickupViewMesh=LodMesh'UTron.TronHealth'
     MaxDesireability=2.000000
     PickupSound=Sound'Botpack.Pickups.UTSuperHeal'
     Mesh=LodMesh'UTron.TronHealth'
     DrawScale=0.200000
     CollisionRadius=26.000000
     CollisionHeight=19.500000
}
