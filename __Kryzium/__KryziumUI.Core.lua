local table=table;
local getn=table.getn
local loadstring=loadstring
local g=function(x) return Game:GetService(x) end
local t=function(...)return TweenInfo.new(...) end;
local tween=function(...)return g'TweenService':Create(...)end;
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
    Designer.Parent=RobloxFolder;
    Designer['_Primary'].PrimaryCorner.BottomLeftRadius=UDim.new(0,5)
    Designer['_Primary'].PrimaryCorner.BottomRightRadius=UDim.new(0,5)
    Designer['_Primary']['_Header'].Frame.HeaderCorner.BottomLeftRadius=UDim.new(0,0)
    Designer['_Primary']['_Header'].Frame.HeaderCorner.BottomRightRadius=UDim.new(0,0)
    Designer['_Primary']['_Header'].Frame.HeaderInner.HeaderCornerInner.BottomLeftRadius=UDim.new(0,0)
    Designer['_Primary']['_Header'].Frame.HeaderInner.HeaderCornerInner.BottomRightRadius=UDim.new(0,0)
    local Tabs={}
    local SelectedTab--Tabs[num]: [1]> Instance; [2]> UDim2...
    local Parents={
        [1]=Make('Folder',{Parent=RobloxFolder,Name='__Kryzium.DesignerConstants'});
        [2]=Make('Folder',{Parent=RobloxFolder,Name='__Kryzium.EventSigners'});
        [3]=Make('Folder',{Parent=RobloxFolder,Name='__Kryzium.FunctionsLoad'});
    }
    local SoundEffects=Make('Folder',{
        Name='__Kryzium.SoundEffects',
        Parent=RobloxFolder
    })
    local SoundEffectsLoads={
        [1]=Make('Sound',{
            Parent=SoundEffects,
            SoundId='rbxassetid://87061775498714',
            Volume=1
        })
    };
    local SelectTabEvent=Make('BindableEvent',{Name='SelectTabEvent',Parent=Parents[2]})
    Designer['_Primary'].ItemGrid.Parent=Parents[1]
    Constants.Parent=Parents[1]
    SelectTabEvent.Event:Connect(function (TabTable,secondary)
        local function Hide()
            for _,v in pairs(Tabs)do
                for _, pro in pairs(v)do
                    if typeof(pro)=='Instance' then
                        local Anim=tween(pro,t(0.5,Enum.EasgingStyle.Quad),{Position=UDim2.new(pro.Position.X.Scale+1,0,pro.Position.Y.Scale,0)})
                        Anim:Play();
                        Anim.Completed:Once(function ()
                            pro.Visible=false;
                        end)
                    end
                end
            end
        end
        if secondary then
            Designer['_Primary'].HudUX.NoTabs.Position=UDim2.new(Designer['_Primary'].HudUX.NoTabs.Position.X.Scale-1,0,Designer['_Primary'].HudUX.NoTabs.Position.Y.Scale,0)
            Hide()
            return
        end
        TabTable[1].Visible=true
        Hide()
        local Anim=tween(TabTable[1],t(0.5,Enum.EasgingStyle.Quad),{Position=TabTable[2]})
        Anim:Play();
    end)
    function Window.NewTab(V1)
        assert(type(V1)=='table','Window.NewTab() promise error: Generic reason. Make sure you use NewTab({...}) to define the properties')
        local NewTab={}
        local G=table.getn(Tabs)+1
        local Active=false;
        Tabs[G] = {
            [1]=Clone(Parents[1]['ItemGrid'],{
                Name='ItemGrid'..G;
                Parent=Designer['_Primary'].HudUX
            })
        };
        Tabs[G][2]=Tabs[G][1].Position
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
        NewSideBarTab.MouseButton1Click:Connect(function ()
            Active=not Active;
            if not Active then
                SelectedTab=nil;
                SelectTabEvent(nil,true)
            else
                SelectedTab=Tabs[G];
                SelectTabEvent:Fire(Tabs[G])
            end

            local v1=g'TweenService':Create(Tabs[G],t(0.5,Enum.EasgingStyle.Quad),{Position=UDim2.new(Tabs[G].Position.X.Scale-1,0,Tabs[G].Position.Y.Scale,0)})
            SoundEffectsLoads[1]:Play();
            v1:Play()
        end)
        Tabs[G+1]=NewSideBarTab
        NewSideBarTab.Parent=Designer['_Primary']._SideBar.ScrollingFrame
        return NewTab;
    end
    return Window
end

return Core
