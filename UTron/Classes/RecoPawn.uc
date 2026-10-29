class RecoPawn extends UTronTournamentPlayer;

// RecoPawnActor for Vader Arcade game type

#exec mesh import mesh=RecoPawn anivfile=Models\RecoPawn_a.3d datafile=Models\RecoPawn_d.3d x=0 y=0 z=0 mlod=0
#exec mesh origin mesh=RecoPawn x=0 y=0 z=0
#exec mesh sequence mesh=RecoPawn seq=All startframe=0 numframes=1

#exec meshmap new meshmap=RecoPawn mesh=RecoPawn
#exec meshmap scale meshmap=RecoPawn x=1.0 y=1.88149 z=3.76298 
//x=1.88149 y=1.88149 z=3.76298

defaultproperties
{
      CarcassType=Class'Botpack.TMale1Carcass'
      Skin=Texture'Botpack.Ammocount.AmmoCountJunk'
      Mesh=Mesh'UTron.RecoPawn'
      bCollideWhenPlacing=True
      MultiSkins(0)=Texture'Botpack.Ammocount.AmmoCountJunk'
      CollisionRadius=495.970001
      CollisionHeight=481.660004
}
