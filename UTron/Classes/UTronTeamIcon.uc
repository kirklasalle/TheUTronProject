class UTronTeamIcon extends Effects;

// Import icons
//#exec TEXTURE IMPORT NAME=TeamIcon FILE=TEXTURES\TeamIcon.PCX GROUP="Icons" MIPS=OFF FLAGS=2
//#exec TEXTURE IMPORT NAME=TeamIcon FILE=TEXTURES\TeamIcon.PCX GROUP="Icons" MIPS=OFF FLAGS=2
//#exec TEXTURE IMPORT NAME=TeamIcon FILE=TEXTURES\TeamIcon.PCX GROUP="Icons" MIPS=OFF FLAGS=2
//#exec TEXTURE IMPORT NAME=TeamIcon FILE=TEXTURES\TeamIcon.PCX GROUP="Icons" MIPS=OFF FLAGS=2

// Import icons
//#exec TEXTURE IMPORT NAME=I_TeamN FILE=TEXTURES\I_TeamN.PCX GROUP="All" MIPS=OFF FLAGS=2
#exec texture IMPORT NAME=TeamB_01 FILE=TEXTURES\TeamB_01.pcx //GROUP="Icons" MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT NAME=TeamR_01 FILE=TEXTURES\TeamR_01.pcx //GROUP="Icons" MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT NAME=TeamG_01 FILE=TEXTURES\TeamG_01.pcx //GROUP="Icons" MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT NAME=TeamY_01 FILE=TEXTURES\TeamY_01.pcx //GROUP="Icons" MIPS=OFF FLAGS=2

defaultproperties
{
      bHidden=True
      RemoteRole=ROLE_SimulatedProxy
      DrawType=DT_Sprite
      Style=STY_None
      Texture=Texture'Botpack.Icons.I_TeamR'
      DrawScale=0.500000
      ScaleGlow=2.000000
      AmbientGlow=160
      Mass=0.000000
}
