//=============================================================================
// UTron2004Assets
// Centralized embedded UTron 1982 / v2.0 Meshes, Textures, and Audio Cues
// compiled directly into UTron2004.u (ARCH-03).
//=============================================================================
class UTron2004Assets extends Object
    abstract;

// Authentic UTron Audio Cues
#exec AUDIO IMPORT FILE="Sounds\DSCthrow3.wav" NAME="DSCthrow3" GROUP="Disc"
#exec AUDIO IMPORT FILE="Sounds\DSCdeflect.wav" NAME="DSCdeflect" GROUP="Disc"
#exec AUDIO IMPORT FILE="Sounds\DSCreturn1.wav" NAME="DSCreturn1" GROUP="Disc"
#exec AUDIO IMPORT FILE="Sounds\DiscBounce.wav" NAME="DiscBounce" GROUP="Disc"
#exec AUDIO IMPORT FILE="Sounds\ARCADESFXSpawn.wav" NAME="ARCADESFXSpawn" GROUP="Arcade"
#exec AUDIO IMPORT FILE="Sounds\ARCADESarkGameStart.wav" NAME="ARCADESarkGameStart" GROUP="Arcade"
#exec AUDIO IMPORT FILE="Sounds\CYCLEengine.wav" NAME="CYCLEengine" GROUP="Cycle"
#exec AUDIO IMPORT FILE="Sounds\CYCLEcycturn.wav" NAME="CYCLEcycturn" GROUP="Cycle"
#exec AUDIO IMPORT FILE="Sounds\CYCLEstart.wav" NAME="CYCLEstart" GROUP="Cycle"
#exec AUDIO IMPORT FILE="Sounds\SFXDeRez.wav" NAME="SFXDeRez" GROUP="SFX"
#exec AUDIO IMPORT FILE="Sounds\MCPGameGrid.wav" NAME="MCPGameGrid" GROUP="MCP"

// Authentic UTron Neon Textures
#exec TEXTURE IMPORT NAME=BlueDisc_01 FILE="Textures\BlueDisc_01.pcx" GROUP="Skins" FLAGS=2
#exec TEXTURE IMPORT NAME=DeadlyDisc_01 FILE="Textures\DeadlyDisc_01.PCX" GROUP="Skins" FLAGS=2
#exec TEXTURE IMPORT NAME=BlueTexture FILE="Textures\BlueTexture.pcx" GROUP="Skins" FLAGS=2
#exec TEXTURE IMPORT NAME=RedTexture FILE="Textures\RedTexture.pcx" GROUP="Skins" FLAGS=2

// Slot-Restored 2-Frame Identity Disc Projectile Mesh
#exec MESH IMPORT MESH=DiscProj ANIVFILE="Models\DiscProj_a.3d" DATAFILE="Models\DiscProj_d.3d" X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=DiscProj X=0 Y=0 Z=0
#exec MESH SEQUENCE MESH=DiscProj SEQ=All STARTFRAME=0 NUMFRAMES=2
#exec MESH SEQUENCE MESH=DiscProj SEQ=Spin STARTFRAME=0 NUMFRAMES=2
#exec MESHMAP NEW MESHMAP=DiscProj MESH=DiscProj
#exec MESHMAP SCALE MESHMAP=DiscProj X=0.10 Y=0.10 Z=0.20
#exec MESHMAP SETTEXTURE MESHMAP=DiscProj NUM=0 TEXTURE=DeadlyDisc_01
#exec MESHMAP SETTEXTURE MESHMAP=DiscProj NUM=1 TEXTURE=BlueDisc_01

// Slot-Restored Identity Disc Pickup Mesh
#exec MESH IMPORT MESH=DiscPickup ANIVFILE="Models\DiscPickup_a.3d" DATAFILE="Models\DiscPickup_d.3d" X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=DiscPickup X=0 Y=0 Z=0
#exec MESH SEQUENCE MESH=DiscPickup SEQ=All STARTFRAME=0 NUMFRAMES=2
#exec MESHMAP NEW MESHMAP=DiscPickup MESH=DiscPickup
#exec MESHMAP SCALE MESHMAP=DiscPickup X=0.10 Y=0.10 Z=0.20
#exec MESHMAP SETTEXTURE MESHMAP=DiscPickup NUM=0 TEXTURE=DeadlyDisc_01
#exec MESHMAP SETTEXTURE MESHMAP=DiscPickup NUM=1 TEXTURE=BlueDisc_01

// Curved 3D Jai-Lai Cesta Pickup Mesh
#exec MESH IMPORT MESH=JaiLaiM ANIVFILE="Models\JaiLaiM_a.3d" DATAFILE="Models\JaiLaiM_d.3d" X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=JaiLaiM X=0 Y=0 Z=0
#exec MESH SEQUENCE MESH=JaiLaiM SEQ=All STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW MESHMAP=JaiLaiM MESH=JaiLaiM
#exec MESHMAP SCALE MESHMAP=JaiLaiM X=0.20 Y=0.20 Z=0.40
#exec MESHMAP SETTEXTURE MESHMAP=JaiLaiM NUM=0 TEXTURE=BlueDisc_01

defaultproperties
{
}
