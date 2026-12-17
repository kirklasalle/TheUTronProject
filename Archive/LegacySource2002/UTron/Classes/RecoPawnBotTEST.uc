class RecoPawnBotTEST extends UTronMaleBotPlus;

#exec mesh import mesh=RecoPawn anivfile=Models\RecoPawn_a.3d datafile=Models\RecoPawn_d.3d x=0 y=0 z=0 mlod=0
#exec mesh origin mesh=RecoPawn x=0 y=0 z=0
#exec mesh sequence mesh=RecoPawn seq=All startframe=0 numframes=1

#exec meshmap new meshmap=RecoPawn mesh=RecoPawn
#exec meshmap scale meshmap=RecoPawn x=1.0 y=1.88149 z=3.76298 
//x=1.88149 y=1.88149 z=3.76298

static function SetMultiSkin(Actor SkinActor, string SkinName, string FaceName, byte TeamNum)
{
	local string MeshName, SkinItem, SkinPackage;

	MeshName = SkinActor.GetItemName(string(SkinActor.Mesh));

	SkinItem = SkinActor.GetItemName(SkinName);
	SkinPackage = Left(SkinName, Len(SkinName) - Len(SkinItem));

	if(SkinPackage == "")
	{
		SkinPackage="UTronPawnsSkins.";
		SkinName=SkinPackage$SkinName;
	}

	if( TeamNum != 255 )
	
	{
		if(!SetSkinElement(SkinActor, 0, SkinName$"1", default.DefaultSkinName))
			SkinName=default.DefaultSkinName;

		SetSkinElement(SkinActor, 1, SkinName$"2", SkinName$"2");
		SetSkinElement(SkinActor, 2, SkinName$"3", SkinName$"3");
		SetSkinElement(SkinActor, 3, SkinName$"4", SkinName$"4");
	}
//no face stuff
//	if( Pawn(SkinActor) != None ) 
//		Pawn(SkinActor).PlayerReplicationInfo.TalkTexture = Texture(DynamicLoadObject(SkinName$"Recognizer5", class'Texture'));
}

defaultproperties
{
      FixedSkin=3
      TeamSkin1=2
      TeamSkin2=1
      DefaultSkinName="UTronPawnSkins.Recognizer"
      DefaultPackage="UTronPawnSkins."
      SelectionMesh="UTron.RecognizerSelect"
      Mesh=Mesh'UTron.RecoPawn'
      AmbientGlow=80
      bCollideWhenPlacing=True
      CollisionRadius=495.970001
      CollisionHeight=481.660004
}
