//-----------------------------------------------------------
//
// Copyright (C) 2002  Mr.Mitchell for Esc (esconline.org).
//
// This program is free software; you can redistribute it and/or
// modify it under the terms of the GNU General Public License
// as published by the Free Software Foundation; either version 2
// of the License, or (at your option) any later version.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with this program; if not, write to the Free Software
// Foundation, Inc., 59 Temple Place - Suite 330, Boston, MA  02111-1307, USA.
//
//-----------------------------------------------------------
//
//  Internet games window
//  - Now only shows custom(mod) tabs when they are derived of
//    EscServerTab instead of UTBrowserServerListWindow.
//    ALSO UPDATE THE .INT's !!!!
//
//-----------------------------------------------------------

class UTronBrowserMainClientWindow extends UTBrowserMainClientWindow;

var config string LANTabName;
var config name ServerListNames[50];
var config bool bKeepMasterServer;

function Created()
{
      local int i, f, j;
      local UWindowPageControlPage P;
      local UBrowserServerListWindow W;
      local class<UBrowserServerListWindow> C;
      local class<UBrowserFavoriteServers> FC;
      local class<UBrowserUpdateServerWindow> MC;
      local string NextWindowClass, NextWindowDesc;

      Super(UWindowClientWindow).Created();

      InfoWindow = UBrowserInfoWindow(Root.CreateWindow(class'UBrowserInfoWindow', 10, 40, 310, 170));
      InfoWindow.HideWindow();

      PageControl = UWindowPageControl(CreateWindow(class'UWindowPageControl', 0, 0, WinWidth, WinHeight));
      PageControl.SetMultiLine(True);

      // Add MOTD
      MC = class<UBrowserUpdateServerWindow>(DynamicLoadObject(UpdateServerClass, class'Class'));
      MOTD = PageControl.AddPage(MOTDName, MC);

      // Add IRC
      IRC = PageControl.AddPage(IRCName, class'UBrowserIRCWindow');

      // Add favorites
      FC = class<UBrowserFavoriteServers>(DynamicLoadObject(FavoriteServersClass, class'Class'));
      Favorites = PageControl.AddPage(FavoritesName, FC);

      C = class<UBrowserServerListWindow>(DynamicLoadObject(ServerListWindowClass, class'Class'));

      for(i=0; i<50; i++)
      {
            if(ServerListNames[i] == '')
                  break;

            P = PageControl.AddPage("", C, ServerListNames[i]);
            if(string(ServerListNames[i]) ~= LANTabName)
                  LANPage = P;

            W = UBrowserServerListWindow(P.Page);
            if(W.bHidden)
                  PageControl.DeletePage(P);

            // Give tab a caption
            if(W.ServerListTitle != "")
                  P.SetCaption(W.ServerListTitle);
            else
                  P.SetCaption(Localize("ServerListTitles", string(ServerListNames[i]), "UBrowser"));

            FactoryWindows[i] = W;
      }

      // Load custom UBrowser pages
      if(i < 50)
      {
            j = 0;
            GetPlayerOwner().GetNextIntDesc(ServerListWindowClass, j, NextWindowClass, NextWindowDesc);
            while( NextWindowClass != "" && i < 50 )
            {
                  C = class<UBrowserServerListWindow>(DynamicLoadObject(NextWindowClass, class'Class'));
                  if( C != None )
                  {
                        ServerListNames[i] = '';
                        P = PageControl.AddPage("", C);
                        W = UBrowserServerListWindow(P.Page);
                        if(W.bHidden)
                              PageControl.DeletePage(P);
                        if(W.ServerListTitle != "")
                              P.SetCaption(W.ServerListTitle);
                        else
                              P.SetCaption(NextWindowDesc);
                        FactoryWindows[i] = W;
                        i++;
                  }
                  j++;
                  GetPlayerOwner().GetNextIntDesc(ServerListWindowClass, j, NextWindowClass, NextWindowDesc);
            }
      }
}
 /*
function NewMasterServer(string M)
{
      local int i, j;
      local string NewServers[10];
      local string T;
      local bool bHadNewServer;

      i = 0;
      while(M != "")
      {
            j = InStr(M, Chr(13));
            if(j != -1)
            {
                  T = Left(M, j);
                  M = Mid(M, j+1);
            }
            else
            {
                  T = M;
                  M = "";
            }
            if(T != "")
                  NewServers[i++] = T;
      }

      if(!bKeepMasterServer)
      {
            for(i=0; i<20; i++)
            {
                  if(ServerListNames[i] == 'UBrowserAll')
                  {
                        bHadNewServer = False;
                        for(j=0; j<9; j++)
                        {
                              if(FactoryWindows[i].ListFactories[j] != NewServers[j])
                              {
                                    Log("Received new master server ["$j$"] from UpdateServer: "$NewServers[j]);
                                    FactoryWindows[i].ListFactories[j] = NewServers[j];
                                    FactoryWindows[i].ListFactories[j+1] = "";
                                    bHadNewServer = True;
                              }
                        }
                        if(bHadNewServer)
                        {
                              if(FactoryWindows[i].bHadInitialRefresh)
                                    FactoryWindows[i].Refresh(False, True);
                              FactoryWindows[i].SaveConfig();
                        }
                  }
            }
      }
}
     */
function SaveConfigs()
{
      SaveConfig();
}

defaultproperties
{
      LANTabName="UBrowserLAN"
      ServerListNames(0)="UBrowserAll"
      ServerListNames(1)="UBrowserLAN"
      ServerListNames(2)="None"
      ServerListNames(3)="None"
      ServerListNames(4)="None"
      ServerListNames(5)="None"
      ServerListNames(6)="None"
      ServerListNames(7)="None"
      ServerListNames(8)="None"
      ServerListNames(9)="None"
      ServerListNames(10)="None"
      ServerListNames(11)="None"
      ServerListNames(12)="None"
      ServerListNames(13)="None"
      ServerListNames(14)="None"
      ServerListNames(15)="None"
      ServerListNames(16)="None"
      ServerListNames(17)="None"
      ServerListNames(18)="None"
      ServerListNames(19)="None"
      ServerListNames(20)="None"
      ServerListNames(21)="None"
      ServerListNames(22)="None"
      ServerListNames(23)="None"
      ServerListNames(24)="None"
      ServerListNames(25)="None"
      ServerListNames(26)="None"
      ServerListNames(27)="None"
      ServerListNames(28)="None"
      ServerListNames(29)="None"
      ServerListNames(30)="None"
      ServerListNames(31)="None"
      ServerListNames(32)="None"
      ServerListNames(33)="None"
      ServerListNames(34)="None"
      ServerListNames(35)="None"
      ServerListNames(36)="None"
      ServerListNames(37)="None"
      ServerListNames(38)="None"
      ServerListNames(39)="None"
      ServerListNames(40)="None"
      ServerListNames(41)="None"
      ServerListNames(42)="None"
      ServerListNames(43)="None"
      ServerListNames(44)="None"
      ServerListNames(45)="None"
      ServerListNames(46)="None"
      ServerListNames(47)="None"
      ServerListNames(48)="None"
      ServerListNames(49)="None"
      bKeepMasterServer=False
      ServerListWindowClass="UTronBrowser.UTronBrowserServerListWindow"
      UpdateServerClass="UTronBrowser.UTronBrowserUpdateServerWindow"
}
