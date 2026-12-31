local table=table;
local typeof=typeof
local getn=table.getn
local loadstring=loadstring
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
    local Designer=loadstring(game:HttpGet'https://raw.githubusercontent.com/dircs/kryzium/refs/heads/main/__Kryzium/__KryziumUI.Designer.lua')()
    local Constants=loadstring(game:HttpGet'https://raw.githubusercontent.com/dircs/kryzium/refs/heads/main/__Kryzium/__KryziumUI.DesignerConstants.lua')();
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
    local SelectedTab--Tabs[num] (table): [1]> Instance; [2]> UDim2...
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
    local TWI=t(.09);
    local function safeTween(inst, info, props, tag)
        if typeof(inst) ~= "Instance" then
            warn(string.format("[safeTween:%s] Esperava Instance, veio %s (%s)", tostring(tag), typeof(inst), tostring(inst)))
            return nil
        end
        local ok, result = pcall(function()
            return g'TweenService':Create(inst, info, props)
        end)
        if not ok then
            warn(string.format("[safeTween:%s] Falha no Create em %s: %s", tostring(tag), inst:GetFullName(), tostring(result)))
            return nil
        end
        return result
    end

    local function playTween(anim)
        if anim then
            anim:Play()
        end
        return anim
    end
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
            tween(Frame,TWI,{
                Position=UDim2.new(
                    FramePos.X.Scale,
                    FramePos.X.Offset+Delta.X,
                    FramePos.Y.Scale,
                    FramePos.Y.Offset+Delta.Y
                )
            }):Play();
        end
    end)

SelectTabVisual.Event:Connect(function(MainDetails)
		local selectedTabButton = MainDetails and MainDetails.Parent

		for _, TableObject in pairs(Tabs) do
			if type(TableObject) ~= "table" then
				continue
			end
			for _, Object in pairs(TableObject) do
				if typeof(Object) == "Instance" and Object:IsA("GuiObject") and Object.Name == "Tab" then
					local tabDetails = Object:FindFirstChild("MainDetails")
					local tabName = Object:FindFirstChild("TabName")
					local mainFrame = tabDetails and tabDetails:FindFirstChild("Main")
					local lineFrame = tabDetails and tabDetails:FindFirstChild("Line")

					if Object ~= selectedTabButton then
						if tabName and tabName:IsA("TextLabel") then
							playTween(safeTween(tabName, t(0.1, Enum.EasingStyle.Quad), {
								TextColor3 = Color3.fromRGB(148, 163, 184)
							}, "ResetTabNameColor"))
						end
						if mainFrame and mainFrame:IsA("GuiObject") then
							playTween(safeTween(mainFrame, t(0.1), { BackgroundTransparency = 1 }, "ResetMainFade"))
						end
						if lineFrame and lineFrame:IsA("GuiObject") then
							playTween(safeTween(lineFrame, t(0.1), { BackgroundTransparency = 1 }, "ResetLineFade"))
						end
					end
				end
			end
		end

		if not MainDetails then
			print("MainDetails")
			return
		end

		local Line = MainDetails:FindFirstChild("Line")
		local Main = MainDetails:FindFirstChild("Main")
		local TabName = selectedTabButton and selectedTabButton:FindFirstChild("TabName")

		if Line and Line:IsA("GuiObject") then
			local Color = Color3.fromRGB(255, 0, 0)
			local WhiteAnim = safeTween(Line, t(0.2), { BackgroundColor3 = Color3.fromRGB(255, 255, 255) }, "LineWhite")
			local BackAnim = safeTween(Line, t(0.2), { BackgroundColor3 = Color }, "LineBack")
			local TAnim = safeTween(Line, t(0.4), { BackgroundTransparency = 0 }, "LineShow")

			playTween(WhiteAnim)
			playTween(TAnim)
			if WhiteAnim then
				WhiteAnim.Completed:Once(function()
					playTween(BackAnim)
				end)
			end
		end

		if Main and Main:IsA("GuiObject") then
			local MainAnim = safeTween(Main, t(0.4), { BackgroundTransparency = 0.5 }, "MainShow")
			playTween(MainAnim)
		end

		if TabName and TabName:IsA("TextLabel") then
			local Chart = safeTween(TabName, t(0.1), { TextColor3 = Color3.fromRGB(255, 255, 255) }, "TabNameWhite")
			local NormalColorChart = safeTween(TabName, t(0.1), { TextColor3 = Color3.fromRGB(148, 163, 184) }, "TabNameReset")
			local TabAnim = safeTween(TabName, t(0.1), { Position = UDim2.new(0.291, 0, 0.1, 0) }, "TabNameBump")
			local TabAnimReverse = safeTween(TabName, t(0.1), { Position = UDim2.new(0.241, 0, 0.1, 0) }, "TabNameBack")

			playTween(Chart)
			playTween(TabAnim)
			if TabAnim then
				TabAnim.Completed:Once(function()
					playTween(TabAnimReverse)
					playTween(NormalColorChart)
				end)
			end
		end
	end)
    -- SelectTabVisual.Event:Connect(function (MainDetails)
    --     for _,TableObject in pairs(Tabs)do
    --         for _,Object in pairs(TableObject)do
    --             if typeof(Object)=='Instance' and Object:IsA'TextLabel' and Object.Name=='Tab' then
    --                 local s,e=pcall(function ()
    --                     local NormalColor=g('TweenService'):Create(GetObject(Object,'TabName'),TweenInfo.new(0.1,Enum.EasingStyle.Quad),{TextColor3=Color3.fromRGB(148, 163, 184)})
    --                     local FadeMain=tween(GetObject(Object.MainDetails,'Main'),t(0.1),{BackgroundTransparency=1});
    --                     local FadeLine=tween(GetObject(Object.MainDetails,'Line'),t(0.1),{BackgroundTransparency=1});
    --                     FadeMain:Play();
    --                     FadeLine:Play();
    --                     NormalColor:Play()
    --                 end)
    --                 print(s..': '..e)
    --             end
    --         end
    --     end
    --     if not MainDetails then print('MainDetails') return end;
    --     local Line=MainDetails['Line'];
    --     local Main=MainDetails['Main'];

    --     local TabName=MainDetails.Parent['TabName'];

    --     local Color=Color3.fromRGB(255,0,0)--Line.BackgroundColor3
    --     local WhiteAnim=tween(Line,t(0.2),{BackgroundColor3=Color3.fromRGB(255,255,255)});
    --     local BackAnim=tween(Line,t(0.2),{BackgroundColor3=Color});
    --     local TAnim=tween(Line,t(0.4),{BackgroundTransparency=0});

    --     local Chart=tween(MainDetails.Parent['TabName'],t(0.1),{TextColor3=Color3.fromRGB(255,255,255)})
    --     local NormalColorChart=tween(MainDetails.Parent['TabName'],t(0.1),{TextColor3=Color3.fromRGB(148, 163, 184)})

    --     local TabAnim=tween(TabName,t(0.1),{Position=UDim2.new(0.291, 0,0.1, 0)})
    --     local TabAnimReverse=tween(TabName,t(0.1),{Position=UDim2.new(0.241, 0,0.1, 0)})

    --     local MainAnim=tween(Main,t(0.4),{BackgroundTransparency=0});
    --     WhiteAnim:Play();
    --     MainAnim:Play()
    --     TabAnim:Play()
    --     Chart:Play();
    --     MainAnim.Completed:Once(function ()
    --         TAnim:Play();
    --     end)
    --     WhiteAnim.Completed:Once(function ()
    --         TabAnimReverse:Play();
    --         BackAnim:Play()
    --         NormalColorChart:Play()
    --     end)
    -- end)
    SelectTabEvent.Event:Connect(function (TabTable,secondary)
        --1.228, 0,0.097, 0
        local function Hide()
            for _,v in pairs(Tabs)do
                for i,a in pairs(v)do
                    if typeof(i)=='Instance' and i.Name~='Tab' then
                        local Anim=tween(i,t(1),{Position=UDim2.new(1.228, 0,0.097, 0)})
                        Anim:Play()
                    end
                end
            end
        end
        if secondary then
            Hide()
            Designer['_Primary'].HudUX.NoTabs.Position=UDim2.new(0.494, 0,0.541, 0)
            return
        end
        TabTable[1].Visible=true
        Hide()
        pcall(function (...)
            local Anim=tween(TabTable[1],t(0.5,Enum.EasingStyle.Quad),{Position=UDim2.new(TabTable[2].X.Scale,TabTable[2].X.Offset,TabTable[2].Y.Scale,TabTable[2].Y.Offset)})
            Anim:Play();
        end)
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
        local MainDetails=Make('Frame',{
            Name='MainDetails';
            Size=UDim2.new(1,0,1,0);
            BackgroundTransparency=1;
            Parent=NewSideBarTab;
        })
        local Line=Make('Frame',{
            Name='Line';
            Size=UDim2.new(0.1,0,1,0);
            BackgroundColor3=Color3.fromRGB(255,0,0);
            BackgroundTransparency=1;
            Parent=MainDetails;
            ZIndex=-1
        })
        local Main=Make('Frame',{
            Name='Main';
            Position=UDim2.new(0.02, 0,0, 0);
            Size=UDim2.new(0.97, 0,1, 0);
            BackgroundColor3=Color3.fromRGB(25, 12, 12);
            BackgroundTransparency=1;
            Parent=MainDetails;
        })
        local RadiusLine=Make('UICorner',{
            CornerRadius=UDim.new(0,5);
            Parent=Line
        })
        local RadiusMain=Make('UICorner',{
            CornerRadius=UDim.new(0,5);
            Parent=Main
        })
        local TabName=Make('TextLabel',{
            Name='TabName';
            Position=UDim2.new(0.241, 0,0.1, 0);
            FontFace=Font.new("rbxasset://fonts/families/Ubuntu.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal);
            Text='Normal';
            TextColor3=Color3.fromRGB(148, 163, 184);
            TextScaled=true;
            Size=UDim2.new(0.759, 0,0.8, 0);
            BackgroundTransparency=1;
            Parent=NewSideBarTab;
        })
        local Icon=Make('ImageLabel',{
            Name='Icon';
            ImageColor3=Color3.fromRGB(148, 163, 184);
            BackgroundTransparency=1;
            Image='rbxassetid://90772598877161';
            ResampleMode=Enum.ResamplerMode.Pixelated;
            Position=UDim2.new(0.017, 0,0.167, 0);
            Size=UDim2.new(0.172, 0,0.667, 0);
            Parent=NewSideBarTab;
        })
        NewSideBarTab.MouseButton1Click:Connect(function ()
            Active=not Active;
            if not Active then
                SelectedTab=nil;
                SelectTabEvent:Fire(nil,true)
                SelectTabVisual:Fire(nil)
            else
                SelectedTab=Tabs[G];
                SelectTabEvent:Fire(Tabs[G])
                SelectTabVisual:Fire(MainDetails)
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
