local table=table;
local typeof=typeof
local getn=table.getn
local Color3=Color3
local UDim=UDim
local UDim2=UDim2
local Enum=Enum
local TweenInfo=TweenInfo
local Font=Font
local Instance=Instance
local game=game;
local task=task
local loadstring=loadstring
local string=string;
local len=string.len
local g=function(x) return game:GetService(x) end
local t=function(...)return TweenInfo.new(...) end;
local tween=function(...)return g'TweenService':Create(...)end;

local Core = {}

local CoreGui=g('CoreGui')
local UserInputService=g'UserInputService'

local Modify=function(cn,Table)
    assert(type(Table)=='table','internal error Second argument expects an Table but received nil')

    for i,v in pairs(Table)do
        if type(i)=='number'then
            cn.Parent=v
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

local GetObject=function(Object,Name)
    return Object:WaitForChild(tostring(Name))
end;

function Core:MakeWindow(Values)
    assert(type(Values)=='table','First argument for MakeWindow expects a table for definition of its special properties')
    
    local Window={}
    local Designer=loadstring(game:HttpGet'https://raw.githubusercontent.com/dircs/kryzium/refs/heads/main/KryziumV2/__Kryzium/__KryziumUI.Designer.lua')()
    local Constants=loadstring(game:HttpGet'https://raw.githubusercontent.com/dircs/kryzium/refs/heads/main/KryziumV2/__Kryzium/__KryziumUI.DesignerConstants.lua')();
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
    --[[
    NOTE
    SelectedTab: table
    SelectedTab[1]: Instance.ClassName >> Frame (ItemGrid (1,2,3...))
    SelectedTab[2]: UDim2 >> SelectedTab[1].Position
    SelectedTab[3]: Instance.ClassName >> TextButton (Tab)
    ]]
    local SelectedTab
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
    local SelectTabVisual=Make('BindableEvent',{Name='SelectTabVisual',Parent=Parents[2]})
    Designer['_Primary'].ItemGrid.Parent=Parents[1]
    Constants.Parent=Parents[1]

    local Drag=false;
    local MousePos;
    local FramePos;
    local Frame=Designer['_Primary'];
    
    Frame['_Header'].InputBegan:Connect(function(Input)
        if Input.UserInputType==Enum.UserInputType.MouseButton1 or Input.UserInputType==Enum.UserInputType.Touch then
            Drag=true;
            MousePos=Input.Position;
            FramePos=Frame.Position;
            Input.Changed:Connect(function()
                if Input.UserInputState==Enum.UserInputState.End then
                    Drag=false;
                end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(Input)
        if Drag and(Input.UserInputType==Enum.UserInputType.MouseMovement or Input.UserInputType==Enum.UserInputType.Touch)then
            local Delta=Input.Position-MousePos;
            tween(Frame,t(0.2,Enum.EasingStyle.Quad),{
                Position=UDim2.new(
                    FramePos.X.Scale,
                    FramePos.X.Offset+Delta.X,
                    FramePos.Y.Scale,
                    FramePos.Y.Offset+Delta.Y
                )
            }):Play();
        end
    end)
    local Actives={}
    local PlayTween=function (i,ti,g)
        if Actives[i] then
            Actives[i]:Cancel()
        end
        local a=tween(i,ti,g);
        Actives[i]=a
        a:Play()
        return a
    end
    local function ShowTab(MainDetails,IsSuccess)
        local Line=MainDetails['Line'];
        local Main=MainDetails['Main'];
        local TabName=MainDetails.Parent['TabName'];
        if IsSuccess then
            PlayTween(Main,t(0.4),{BackgroundTransparency=1});
            PlayTween(Line,t(0.4),{BackgroundTransparency=1});
            return
        end
        local Color=Color3.fromRGB(255,0,0)--Line.BackgroundColor3
        local WhiteAnim=tween(Line,t(0.2),{BackgroundColor3=Color3.fromRGB(255,255,255)});
        local BackAnim=tween(Line,t(0.2),{BackgroundColor3=Color});
        local TAnim=tween(Line,t(0.4),{BackgroundTransparency=0});
        local Chart=tween(MainDetails.Parent['TabName'],t(0.1),{TextColor3=Color3.fromRGB(255,255,255)})
        local NormalColorChart=tween(MainDetails.Parent['TabName'],t(0.1),{TextColor3=Color3.fromRGB(148, 163, 184)})
        local TabAnim=tween(TabName,t(0.1),{Position=UDim2.new(0.291, 0,0.1, 0)})
        local TabAnimReverse=tween(TabName,t(0.1),{Position=UDim2.new(0.241, 0,0.1, 0)})
        local MainAnim=tween(Main,t(0.4),{BackgroundTransparency=0});

        WhiteAnim:Play();
        MainAnim:Play()
        TabAnim:Play()
        Chart:Play();
        MainAnim.Completed:Once(function ()
            TAnim:Play();
        end)
        WhiteAnim.Completed:Once(function ()
            TabAnimReverse:Play();
            BackAnim:Play()
            NormalColorChart:Play()
        end)
    end
    SelectTabVisual.Event:Connect(function ()
        for _,v in pairs(Designer['_Primary']._SideBar.ScrollingFrame:GetChildren())do
            if v:IsA'TextButton' then
                local MainDetails=v.MainDetails;
                local Line,Main=MainDetails.Line,MainDetails.Main;
                PlayTween(Line,t(0.1),{BackgroundTransparency=1})
                PlayTween(Main,t(0.1),{BackgroundTransparency=1})
            end
        end
    end)
    SelectTabEvent.Event:Connect(function (TabTable,secondary)
        local function Hide()
            for _,v in pairs(Designer['_Primary'].HudUX:GetChildren())do
                if v:IsA'ScrollingFrame' then
                    PlayTween(v,t(0.3),{Position=UDim2.new(1.228,0,0.097,0)})
                end
            end
            -- for _,v in pairs(Tabs)do
            --     for i,a in pairs(v)do
            --         if typeof(i)=='Instance' and i.Name~='Tab' then
            --             local Anim=tween(i,t(1),{Position=UDim2.new(1.228, 0,0.097, 0)})
            --             Anim:Play()
            --         end
            --     end
            -- end
        end
        if not secondary then
            Hide()
            return
        end
        TabTable[1].Visible=true
        Hide()
        pcall(function (...)
            local Anim=tween(TabTable[1],t(0.5,Enum.EasingStyle.Quad),{Position=UDim2.new(TabTable[2].X.Scale,TabTable[2].X.Offset,TabTable[2].Y.Scale,TabTable[2].Y.Offset)})
            Anim:Play();
        end)
    end)
    local CanSearch=false
    local Boxes=false;
    Designer['_Primary'].Search.MouseButton1Click:Connect(function ()
        CanSearch=not CanSearch
        tween(Designer['_Primary'].Info.UIShadow,t(0.5),{Transparency=1}):Play()
        tween(Designer['_Primary'].Git.UIShadow,t(0.5),{Transparency=1}):Play()
        Designer['_Primary'].Info.InfoBox.Visible=false;
        Designer['_Primary'].Git.InfoBox.Visible=false;
        if CanSearch==true then
            Designer['_Primary'].Search.Frame.Visible=true
            tween(Designer['_Primary'].Search.UIShadow,t(0.5),{Transparency=0.5}):Play()
            tween(Designer['_Primary'].Search.Frame,t(0.5),{Position=UDim2.new(-20.441, 0,0, 0)}):Play()
            tween(Designer['_Primary'].Search.Frame,t(0.5),{Size=UDim2.new(14.048, 100,1, 0)}):Play()
            tween(Designer['_Primary'].Search.Frame.TextBox,t(0.5),{TextTransparency=0}):Play()
        else
            tween(Designer['_Primary'].Search.UIShadow,t(0.5),{Transparency=1}):Play()
            local Close,Close2=tween(Designer['_Primary'].Search.Frame,t(0.5),{Size=UDim2.new(-4.95925283, 100, 1, 0)}),tween(Designer['_Primary'].Search.Frame,t(0.5),{Position=UDim2.new(-1.391, 0,0, 0)})
            tween(Designer['_Primary'].Search.Frame.TextBox,t(0.5),{TextTransparency=1}):Play()
            Close2:Play()
            Close:Play()
            Close.Completed:Once(function ()
                Designer['_Primary'].Search.Frame.Visible=false;
            end)
        end
    end)
    Designer['_Primary'].Git.MouseButton1Click:Connect(function ()
        Boxes=not Boxes
        Designer['_Primary'].Info.InfoBox.Visible=false;
        Designer['_Primary'].Git.InfoBox.Visible=Boxes
        tween(Designer['_Primary'].Info.UIShadow,t(0.5),{Transparency=1}):Play()
        tween(Designer['_Primary'].Search.UIShadow,t(0.5),{Transparency=1}):Play()
        if Boxes==true then
            Designer['_Primary'].Git.UIShadow.Enabled=true;
            Designer['_Primary'].Git.UIShadow.Transparency=0
            tween(Designer['_Primary'].Git.UIShadow,t(0.5),{Transparency=0.5}):Play()
        elseif Boxes==false then
            tween(Designer['_Primary'].Git.UIShadow,t(0.5),{Transparency=1}):Play()
            local Close,Close2=tween(Designer['_Primary'].Search.Frame,t(0.5),{Size=UDim2.new(-4.95925283, 100, 1, 0)}),tween(Designer['_Primary'].Search.Frame,t(0.5),{Position=UDim2.new(-1.391, 0,0, 0)})
            tween(Designer['_Primary'].Search.Frame.TextBox,t(0.5),{TextTransparency=1}):Play()
            Close2:Play()
            Close:Play()
            Close.Completed:Once(function ()
                Designer['_Primary'].Search.Frame.Visible=false;
            end)
        end
    end)
    Designer['_Primary'].Info.MouseButton1Click:Connect(function ()
        Boxes=not Boxes
        Designer['_Primary'].Info.InfoBox.Visible=Boxes;
        Designer['_Primary'].Git.InfoBox.Visible=false
        tween(Designer['_Primary'].Git.UIShadow,t(0.5),{Transparency=1}):Play()
        tween(Designer['_Primary'].Search.UIShadow,t(0.5),{Transparency=1}):Play()
        if Boxes==true then
            Designer['_Primary'].Info.UIShadow.Enabled=true;
            Designer['_Primary'].Info.UIShadow.Transparency=0
            tween(Designer['_Primary'].Info.UIShadow,t(0.5),{Transparency=0.5}):Play()
        elseif Boxes==false then
            tween(Designer['_Primary'].Info.UIShadow,t(0.5),{Transparency=1}):Play()
            local Close,Close2=tween(Designer['_Primary'].Search.Frame,t(0.5),{Size=UDim2.new(-4.95925283, 100, 1, 0)}),tween(Designer['_Primary'].Search.Frame,t(0.5),{Position=UDim2.new(-1.391, 0,0, 0)})
            tween(Designer['_Primary'].Search.Frame.TextBox,t(0.5),{TextTransparency=1}):Play()
            Close2:Play()
            Close:Play()
            Close.Completed:Once(function ()
                Designer['_Primary'].Search.Frame.Visible=false;
            end)
        end
    end)
    function Window.NewTab(...)
        local packed={...}
        if getn(packed)==0 then return end
        assert(type(packed[1])=='table','Window.NewTab() promise error: Generic reason. Make sure you use NewTab({...}) to define the properties')
        local NewTab={}
        local _ObjectSettings=packed[1]
        local G=getn(Tabs)+1
        local Active=false;
        Tabs[G] = {
            [1]=Clone(Parents[1]['ItemGrid'],{
                Name='ItemGrid'..G;
                Parent=Designer['_Primary'].HudUX
            })
        };
        Tabs[G][2]=Tabs[G][1].Position
        local NewSideBarTab=Make('TextButton',{Name='Tab';BackgroundTransparency=1;Size=UDim2.new(0, 200,0, 50);TextTransparency=1})
        local MainDetails=Make('Frame',{Name='MainDetails';Size=UDim2.new(1,0,1,0);BackgroundTransparency=1;Parent=NewSideBarTab;})
        local Line=Make('Frame',{Name='Line';Size=UDim2.new(0.1,0,1,0);BackgroundColor3=Color3.fromRGB(255,0,0);BackgroundTransparency=1;Parent=MainDetails;ZIndex=-1})
        local Main=Make('Frame',{Name='Main';Position=UDim2.new(0.02, 0,0, 0);Size=UDim2.new(0.97, 0,1, 0);BackgroundColor3=Color3.fromRGB(25, 12, 12);BackgroundTransparency=1;Parent=MainDetails;})
        local RadiusLine=Make('UICorner',{CornerRadius=UDim.new(0,5);Parent=Line})
        local RadiusMain=Make('UICorner',{CornerRadius=UDim.new(0,5);Parent=Main})
        local TabName=Make('TextLabel',{Name='TabName';Position=UDim2.new(0.241, 0,0.1, 0);FontFace=Font.new("rbxasset://fonts/families/Ubuntu.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);Text='New Tab';TextColor3=Color3.fromRGB(148, 163, 184);TextScaled=true;Size=UDim2.new(0.759, 0,0.8, 0);BackgroundTransparency=1;Parent=NewSideBarTab;})
        local Icon=Make('ImageLabel',{Name='Icon';ImageColor3=Color3.fromRGB(148, 163, 184);BackgroundTransparency=1;Image='rbxassetid://90772598877161';ResampleMode=Enum.ResamplerMode.Pixelated;Position=UDim2.new(0.017, 0,0.167, 0);Size=UDim2.new(0.172, 0,0.667, 0);Parent=NewSideBarTab;})
        local StringTitle
        if _ObjectSettings.Title then
            assert(type(_ObjectSettings.Title)=='string' or type(_ObjectSettings.Title)=='number','Unable to cast Title to string for tab #'..G)
            local ConvertedStr=tostring(_ObjectSettings.Title)
            local Title
            if len(ConvertedStr)>7 then
                Title=string.sub(ConvertedStr,1,7)
            else
                Title=ConvertedStr
            end
            StringTitle=ConvertedStr
            Title=Title..'...';
        end
        if _ObjectSettings.Image then
            warn('Unavailable operation')
        end
        NewSideBarTab.MouseButton1Click:Connect(function ()
            Active=not Active;
            if Active==true then
                SelectedTab=Tabs[G];
                SelectTabEvent:Fire(Tabs[G],true)
                SelectTabVisual:Fire()
                ShowTab(MainDetails)
                for _,v in pairs(Designer['_Primary'].HudUX:GetChildren())do
                    if v:IsA'ScrollingFrame' then
                        if getn(v.Frame:GetChildren())~=0 then
                            Designer['_Primary'].HudUX.NoTabs.Position=UDim2.new(1.494, 0,0.541, 0)
                        end;
                    end
                end
                for i=1, 4 do
                    MainDetails.Main.BackgroundTransparency=0
                    task.wait(0.1)
                end;
            elseif Active==false then
                SelectedTab=Tabs[G];
                SelectTabEvent:Fire(Tabs[G],false)
                SelectTabVisual:Fire()
                --'Update'
                PlayTween(Main,t(0.4),{BackgroundTransparency=1});
                PlayTween(Line,t(0.4),{BackgroundTransparency=1});
                Designer['_Primary'].HudUX.NoTabs.Position=UDim2.new(0.494, 0,0.541, 0)
            end
            local grid=Tabs[G][1]
            if typeof(grid)=='Instance' and grid:IsA'GuiObject' then
                pcall(function (...)
                    local uim=UDim2.new(grid.Position.X.Scale - 1,0,grid.Position.Y.Scale,0)
                    local v1=tween(grid,t(0.5,Enum.EasingStyle.Quad),{Position=uim})
                    SoundEffectsLoads[1]:Play();
                    v1:Play()
                end)
            else
                warn('Unidentified object',grid,typeof(grid))
            end
        end)
        Tabs[G][#Tabs[G]+1]=NewSideBarTab
        NewSideBarTab.Parent=Designer['_Primary']._SideBar.ScrollingFrame
        return NewTab;
    end
    return Window
end

return Core
