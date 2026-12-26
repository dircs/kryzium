local s={}

local props={
	{ 'Instance',{ 'Name' } },
	{ 'ScreenGui',{ 'DisplayOrder','IgnoreGuiInset','ResetOnSpawn','ZIndexBehavior','Enabled' } },
	{ 'GuiObject',{
		'AnchorPoint','AutomaticSize','BackgroundColor3','BackgroundTransparency',
		'BorderColor3','BorderMode','BorderSizePixel','ClipsDescendants',
		'LayoutOrder','Position','Rotation','Size','SizeConstraint',
		'Visible','ZIndex','Active',
	} },
	{ 'TextLabel',{ 'Text','TextColor3','TextSize','TextScaled','TextWrapped','TextTransparency',
		'TextStrokeColor3','TextStrokeTransparency','TextXAlignment','TextYAlignment','FontFace','RichText' } },
	{ 'TextButton',{ 'Text','TextColor3','TextSize','TextScaled','TextWrapped','TextTransparency',
		'TextStrokeColor3','TextStrokeTransparency','TextXAlignment','TextYAlignment','FontFace','RichText',
		'AutoButtonColor' } },
	{ 'TextBox',{ 'Text','PlaceholderText','PlaceholderColor3','TextColor3','TextSize','TextScaled',
		'TextWrapped','TextTransparency','TextXAlignment','TextYAlignment','FontFace',
		'ClearTextOnFocus','MultiLine' } },
	{ 'ImageLabel',{ 'Image','ImageColor3','ImageTransparency','ScaleType','SliceCenter','SliceScale',
		'ImageRectOffset','ImageRectSize' } },
	{ 'ImageButton',{ 'Image','ImageColor3','ImageTransparency','ScaleType','SliceCenter','SliceScale',
		'ImageRectOffset','ImageRectSize','AutoButtonColor' } },
	{ 'ScrollingFrame',{ 'CanvasSize','AutomaticCanvasSize','ScrollBarThickness','ScrollBarImageColor3',
		'ScrollingDirection','ScrollingEnabled' } },
	{ 'UICorner',{ 'CornerRadius','BottomLeftRadius','BottomRightRadius','TopLeftRadius','TopRightRadius' } },
	{ 'UIStroke',{ 'Color','Thickness','Transparency','ApplyStrokeMode','LineJoinMode' } },
	{ 'UIPadding',{ 'PaddingTop','PaddingBottom','PaddingLeft','PaddingRight' } },
	{ 'UIGradient',{ 'Color','Transparency','Rotation','Offset' } },
	{ 'UIListLayout',{ 'Padding','FillDirection','HorizontalAlignment','VerticalAlignment','SortOrder' } },
	{ 'UIGridLayout',{ 'CellPadding','CellSize','FillDirection','HorizontalAlignment','VerticalAlignment','SortOrder' } },
	{ 'UIScale',{ 'Scale' } },
    { 'UIShadow',{ 'BlurRadius','Color','Inset','Mode','Transparency','ZIndex' } },
	{ 'UIAspectRatioConstraint',{ 'AspectRatio','AspectType','DominantAxis' } },
	{ 'UISizeConstraint',{ 'MinSize','MaxSize' } },
	{ 'UITextSizeConstraint',{ 'MinTextSize','MaxTextSize' } },
}

local getn=function (n)
    if n==math.huge then return 'math.huge' end
    if n== -math.huge then return '-math.huge' end
    return string.format('%.10g',n)
end
local color=function (c3)
    return string.format('Color3.fromRGB(%d,%d,%d)',math.round(c.R*255),math.round(c.G*255),math.round(c.B*255))
end
local getv=function (T)
    local t=typeof(T)
    if t=='string' then
        return string.format('%q',T);
    elseif t=='number'then
        return tostring(T);
    elseif t=='boolean'or t=='EnumItem'then
        return tostring(T);
    elseif t=='Color3'then
        return color(T);
    elseif t=='UDim'then
        return string.format('UDim.new(%s,%s)',getn(T.Scale),getn(T.Offset))
    elseif t=='UDim2'then
        return string.format('UDim2.new(%s,%s,%s,%s)',getn(T.X.Scale),getn(T.X.Offset),getn(T.Y.Scale),getn(T.Y.Offset))
    elseif t=='Vector2'then
        return string.format('Vector2.new(%s,%s)',getn(T.X),getn(T.Y))
    elseif t=='Rect' then
        return string.format('Rect.new(%s,%s,%s,%s)',getn(T.X),getn(T.Y))
    elseif t=='Font'then
        return string.format('Font.new(%q,%s,%s)',T.Family,tostring(T.Weight),tostring(T.Style))
    elseif t=='ColorSequence'then
        local pp={};
        for i,k in T.Keypoints do
            table.insert(pp,string.format('ColorSequenceKeypoint.new(%s,%s)',getn(k.Time),color(k.Value)))
        end
        return 'ColorSequence.new({'..table.concat(pp,',')..'})'
    elseif t=='NumberSequence'then
        local pp={};
        for i,k in T.Keypoints do
            table.insert(pp,string.format('NumberSequenceKeypoint.new(%s,%s)',getn(k.Time),getn(k.Value),getn(k.Envelope)))
        end
        return 'NumberSequence.new({'..table.concat(pp,',')..'})'
    end
    return nil
end

local function sup(obj)
    return obj:IsA'GuiObjects'or obj:IsA'LayerCollector'or obj:IsA'UIBase'or obj:IsA'Folder';
end

function s.new(root)
    assert(sup(root),'unsupported class: '..root.ClassName)
    local li={}
    local ke={}
    local count={}
    local function cc(obj)
        if not sup(obj) then return end;
        count[obj.ClassName]=(count[obj.ClassName]or 0)+1
        ke[obj]=obj.ClassName..count[obj.ClassName]
        table.insert(li,obj)
        for _,v in obj:GetChildren()do
            cc(v)
        end
    end
    cc(root)
    local core={'--@This script was automatically generated.\nlocal Root={}'};
    for _,obj in li do
        table.insert(core,string.format('Root.%s=Instance.new("%s");',ke[obj],obj.ClassName))
    end
    table.insert(core,'local Primary={')
    for _,obj in li do
        table.insert(core,'\t'..ke[obj]..'={')
        local don={}
        for _,g in props do
            local c,propss=g[1],g[2];
            if obj:IsA(c) then
                for _,ee in propss do
                    if not don[ee] then
                        local ok,v=pcall(function()
                            return obj[ee]
                        end)
                        local txt=ok and getv(v)
                        if txt then
                            don[ee]=true;
                            table.insert(core,string.format('\t\t%s=%s;',ee,txt))
                        end
                    end
                end
            end
        end
        if obj~=root then
            table.insert(core,string.format('\t\tParent=Root.%s',ke[obj.Parent]))
        end
        table.insert(core,'\t};');
    end
    table.insert(core,'};')
    table.insert(core,[[

for k,p in Primary do
    for prop,val in p do
        if prop~='Parent'then
            Root[k][p]=val
        end
    end
end
for k,p in Primary do
    if p.Parent then
        Root[k].Parent=p.Parent
    end;
end
]])
table.insert(core,'return Root.'..ke[root])
return table.concat(core,'\n')
end;