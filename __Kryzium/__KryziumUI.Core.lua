--update
local table=table;
local getn=table.getn
local loadstring=loadstring
local game=game
local Game=Game;

local LucideRoblox=loadstring(Game:HttpGet'https://raw.githubusercontent.com/dircs/kryzium/refs/heads/main/Lucide/Main')();

local Core = {}

local RobloxCoreGui=Game.CoreGui;

local Modify=function(v,Table)
    assert(type(Table)=='table','internal error Second argument expects an Table but received nil')

    for i,v in pairs(Table)do
        if type(i)=='number'then
            v.Parent=i
        else
            v[i]=v;
        end
    end

    return v
end
local Make=function (v,Table)
    return Modify(Instance.new(v),Table)
end

--Merry christmas yall!

function Core:MakeWindow(Values)
    assert(type(Values)=='table','First argument for MakeWindow expects a table for definition of its special properties')
    if getn(Values)==0 then warn('There is no arguments to define the current window. Sorry for that')return end;
    local Window={}
    local Designer=loadstring(Game:HttpGet'https://raw.githubusercontent.com/dircs/kryzium/refs/heads/main/__KryziumUI.Designer.lua')()
    local Constants=loadstring(Game:HttpGet'https://raw.githubusercontent.com/dircs/kryzium/refs/heads/main/__Kryzium/__KryziumUI.DesignerConstants.lua')();
    local RobloxFolder=Make('Folder',{Parent=RobloxCoreGui,Name='RobloxFolder'});
    local Parents={
        [1]=Make('Folder',{Parent=RobloxFolder,Name='__Kryzium.DesignerConstants'});
        [2]=Make('Folder',{Parent=RobloxFolder,Name='__Kryzium.EventSigners'});
        [3]=Make('Folder',{Parent=RobloxFolder,Name='__Kryzium.FunctionsLoad'});
    }

    function Window.NewTab(V1)
        assert(type(V1)=='table','Window.NewTab() promise error: Generic reason. Make sure you use NewTab({...}) to define the properties')
        local NewTab={}
        local NewSideBarTab=Make('TextButton',{
            Name='Tab';
            BackgroundTransparency=1;
            Size=UDim2.new(0, 200,0, 50);
            TextTransparency=1
        })
        local MainDetails=Make('TextButton',{
            Name='MainDetails';
            Parent=NewSideBarTab;
            Size=UDim2.new(1,0,1,0);
            BackgroundTransparency=1;
        })
        local Icon=Make('ImageLabel',{
            Name='Icon';
            Parent=NewSideBarTab;
            Position=UDim2.new(0.017, 0,0.167, 0);
            Size=UDim2.new(0.172, 0,0.667, 0);
        })
        return NewTab;
    end
    return Window
end

return Core
