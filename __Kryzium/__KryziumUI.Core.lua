local table=table;
local getn=table.getn
local loadstring=loadstring
local game=game
local Game=Game;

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
    local RobloxFolder=Make('Folder',{Parent=RobloxCoreGui});
    function Window.NewTab(V1)
        assert(type(V1)=='table','Window.NewTab() promise error: Generic reason. Make sure you use NewTab({...}) to define the properties')
        local NewTab={}

        return NewTab;
    end
    return Window
end

return Core