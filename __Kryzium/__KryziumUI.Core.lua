local table=table;
local getn=table.getn
local loadstring=loadstring
local g=function(x) return Game:GetService(x) end
--
local Core = {}

local CoreGui=g('CoreGui')

local Modify=function(cn,Table)
    assert(type(Table)=='table','internal error Second argument expects an Table but received nil')

    for i,v in pairs(Table)do
        if type(i)=='number'then
            cn.Parent=i
        else
            cn[i]=v;
        end
    end

    return cn
end
local Make=function (v,Table)
    return Modify(Instance.new(v),Table)
end
local Clone=function (v,modifyOptional)
    assert(type(v)=='userdata','internal error Are you sure the #1 argument is an Instance?')
    if modifyOptional and type(modifyOptional)=='table'then
        return Modify(v:Clone(),modifyOptional)
    end
    return v:Clone()
end

--Merry christmas yall!

function Core:MakeWindow(Values)
    assert(type(Values)=='table','First argument for MakeWindow expects a table for definition of its special properties')
    print('MakeWindow call')
    local Window={}
    local Designer=loadstring(Game:HttpGet'https://raw.githubusercontent.com/dircs/kryzium/refs/heads/main/__Kryzium/__KryziumUI.Designer.lua')()
    local Constants=loadstring(Game:HttpGet'https://raw.githubusercontent.com/dircs/kryzium/refs/heads/main/__Kryzium/__KryziumUI.DesignerConstants.lua')();
    local RobloxFolder=Make('Folder',{
        Name='RobloxFolder',
        Parent=CoreGui
    });
    local Tabs={}
    Designer.Parent=RobloxFolder;
    Designer['_Primary'].PrimaryCorner.BottomLeftRadius=UDim.new(0,5)
    Designer['_Primary'].PrimaryCorner.BottomRightRadius=UDim.new(0,5)
    Designer['_Primary']['_Header'].Frame.HeaderCorner.BottomLeftRadius=UDim.new(0,0)
    Designer['_Primary']['_Header'].Frame.HeaderCorner.BottomRightRadius=UDim.new(0,0)
    Designer['_Primary']['_Header'].Frame.HeaderInner.HeaderCornerInner.BottomLeftRadius=UDim.new(0,0)
    Designer['_Primary']['_Header'].Frame.HeaderInner.HeaderCornerInner.BottomRightRadius=UDim.new(0,0)
    local Parents={
        [1]=Make('Folder',{Parent=RobloxFolder,Name='__Kryzium.DesignerConstants'});
        [2]=Make('Folder',{Parent=RobloxFolder,Name='__Kryzium.EventSigners'});
        [3]=Make('Folder',{Parent=RobloxFolder,Name='__Kryzium.FunctionsLoad'});
    }
    Designer['_Primary'].ItemGrid.Parent=Parents[1]
    Constants.Parent=Parents[1]
    function Window.NewTab(V1)
        assert(type(V1)=='table','Window.NewTab() promise error: Generic reason. Make sure you use NewTab({...}) to define the properties')
        local NewTab={}
        local G=table.getn(Tabs)+1
        Tabs[G] = Clone(Parents[1]['ItemGrid'],{
            Name='ItemGrid'..G;
            Parent=Designer['_Primary']
        })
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
        NewSideBarTab.Parent=Designer['_Primary']._SideBar.ScrollingFrame
        return NewTab;
    end
    return Window
end

return Core
