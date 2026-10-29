class UTronMenuGamePriorityList extends UWindowListBoxItem;

var string		GameClassName;
var string		GameName;
//var name		PriorityName;
var bool		bFound;
//var Mesh		WeaponMesh;
//var Texture		WeaponSkin;


function bool ShowThisItem()
{
	return bFound && (Left(GameClassName, 13) ~= "UTronProject." || Left(GameClassName, 8) ~= "BotPack.");
	
}

defaultproperties
{
      GameClassName=""
      GameName=""
      bFound=False
}
