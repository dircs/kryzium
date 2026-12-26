-- GuiSerializer (ModuleScript)
-- Converte uma GUI em código Luau:
--   Root = instâncias (Instance.new)
--   Primary = propriedades de cada instância

local Serializer = {}

-- Propriedades por classe (IsA, então valem para as subclasses)
local PROPRIEDADES = {
	{ "Instance", { "Name" } },
	{ "ScreenGui", { "DisplayOrder", "IgnoreGuiInset", "ResetOnSpawn", "ZIndexBehavior", "Enabled" } },
	{ "GuiObject", {
		"AnchorPoint", "AutomaticSize", "BackgroundColor3", "BackgroundTransparency",
		"BorderColor3", "BorderMode", "BorderSizePixel", "ClipsDescendants",
		"LayoutOrder", "Position", "Rotation", "Size", "SizeConstraint",
		"Visible", "ZIndex", "Active",
	} },
	{ "TextLabel", { "Text", "TextColor3", "TextSize", "TextScaled", "TextWrapped", "TextTransparency",
		"TextStrokeColor3", "TextStrokeTransparency", "TextXAlignment", "TextYAlignment", "FontFace", "RichText" } },
	{ "TextButton", { "Text", "TextColor3", "TextSize", "TextScaled", "TextWrapped", "TextTransparency",
		"TextStrokeColor3", "TextStrokeTransparency", "TextXAlignment", "TextYAlignment", "FontFace", "RichText",
		"AutoButtonColor" } },
	{ "TextBox", { "Text", "PlaceholderText", "PlaceholderColor3", "TextColor3", "TextSize", "TextScaled",
		"TextWrapped", "TextTransparency", "TextXAlignment", "TextYAlignment", "FontFace",
		"ClearTextOnFocus", "MultiLine" } },
	{ "ImageLabel", { "Image", "ImageColor3", "ImageTransparency", "ScaleType", "SliceCenter", "SliceScale",
		"ImageRectOffset", "ImageRectSize" } },
	{ "ImageButton", { "Image", "ImageColor3", "ImageTransparency", "ScaleType", "SliceCenter", "SliceScale",
		"ImageRectOffset", "ImageRectSize", "AutoButtonColor" } },
	{ "ScrollingFrame", { "CanvasSize", "AutomaticCanvasSize", "ScrollBarThickness", "ScrollBarImageColor3",
		"ScrollingDirection", "ScrollingEnabled" } },
	{ "UICorner", { "CornerRadius", "BottomLeftRadius", "BottomRightRadius", "TopLeftRadius", "TopRightRadius" } },
	{ "UIStroke", { "Color", "Thickness", "Transparency", "ApplyStrokeMode", "LineJoinMode" } },
	{ "UIPadding", { "PaddingTop", "PaddingBottom", "PaddingLeft", "PaddingRight" } },
	{ "UIGradient", { "Color", "Transparency", "Rotation", "Offset" } },
	{ "UIListLayout", { "Padding", "FillDirection", "HorizontalAlignment", "VerticalAlignment", "SortOrder" } },
	{ "UIGridLayout", { "CellPadding", "CellSize", "FillDirection", "HorizontalAlignment", "VerticalAlignment", "SortOrder" } },
	{ "UIScale", { "Scale" } },
	{ "UIShadow", { "BlurRadius", "Color", "Inset", "Mode", "Offset", "Spread", "Transparency", "ZIndex" } },
	{ "UIAspectRatioConstraint", { "AspectRatio", "AspectType", "DominantAxis" } },
	{ "UISizeConstraint", { "MinSize", "MaxSize" } },
	{ "UITextSizeConstraint", { "MinTextSize", "MaxTextSize" } },
}

local function num(n)
	if n == math.huge then return "math.huge" end
	if n == -math.huge then return "-math.huge" end
	return string.format("%.10g", n)
end

local function cor(c)
	return string.format("Color3.fromRGB(%d, %d, %d)",
		math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255))
end

-- Transforma um valor em texto Luau
local function valor(v)
	local t = typeof(v)

	if t == "string" then
		return string.format("%q", v)
	elseif t == "number" then
		return num(v)
	elseif t == "boolean" or t == "EnumItem" then
		return tostring(v)
	elseif t == "Color3" then
		return cor(v)
	elseif t == "UDim" then
		return string.format("UDim.new(%s, %s)", num(v.Scale), num(v.Offset))
	elseif t == "UDim2" then
		return string.format("UDim2.new(%s, %s, %s, %s)",
			num(v.X.Scale), num(v.X.Offset), num(v.Y.Scale), num(v.Y.Offset))
	elseif t == "Vector2" then
		return string.format("Vector2.new(%s, %s)", num(v.X), num(v.Y))
	elseif t == "Rect" then
		return string.format("Rect.new(%s, %s, %s, %s)",
			num(v.Min.X), num(v.Min.Y), num(v.Max.X), num(v.Max.Y))
	elseif t == "Font" then
		return string.format("Font.new(%q, %s, %s)", v.Family, tostring(v.Weight), tostring(v.Style))
	elseif t == "ColorSequence" then
		local pontos = {}
		for _, k in v.Keypoints do
			table.insert(pontos, string.format("ColorSequenceKeypoint.new(%s, %s)", num(k.Time), cor(k.Value)))
		end
		return "ColorSequence.new({" .. table.concat(pontos, ", ") .. "})"
	elseif t == "NumberSequence" then
		local pontos = {}
		for _, k in v.Keypoints do
			table.insert(pontos, string.format("NumberSequenceKeypoint.new(%s, %s, %s)",
				num(k.Time), num(k.Value), num(k.Envelope)))
		end
		return "NumberSequence.new({" .. table.concat(pontos, ", ") .. "})"
	end

	return nil -- tipo não suportado
end

local function suportado(obj)
	return obj:IsA("GuiObject") or obj:IsA("LayerCollector") or obj:IsA("UIBase") or obj:IsA("Folder")
end

function Serializer.serializar(raiz: Instance): string
	assert(suportado(raiz), "Classe não suportada: " .. raiz.ClassName)

	local lista = {}    -- ordem de criação
	local chaves = {}   -- [instância] = "Frame1"
	local contador = {}

	local function coletar(obj)
		if not suportado(obj) then return end

		contador[obj.ClassName] = (contador[obj.ClassName] or 0) + 1
		chaves[obj] = obj.ClassName .. contador[obj.ClassName]
		table.insert(lista, obj)

		for _, filho in obj:GetChildren() do
			coletar(filho)
		end
	end
	coletar(raiz)

	local saida = { "--@This script was automatically generated.\nlocal Root = {}" }

	for _, obj in lista do
		table.insert(saida, string.format('Root.%s = Instance.new("%s")', chaves[obj], obj.ClassName))
	end

	table.insert(saida, "\nlocal Primary = {")

	for _, obj in lista do
		table.insert(saida, "\t" .. chaves[obj] .. " = {")

		local feitas = {}
		for _, grupo in PROPRIEDADES do
			local classe, props = grupo[1], grupo[2]
			if obj:IsA(classe) then
				for _, prop in props do
					if not feitas[prop] then
						local ok, v = pcall(function()
							return (obj :: any)[prop]
						end)
						local texto = ok and valor(v)
						if texto then
							feitas[prop] = true
							table.insert(saida, string.format("\t\t%s = %s,", prop, texto))
						end
					end
				end
			end
		end

		if obj ~= raiz then
			table.insert(saida, string.format("\t\tParent = Root.%s,", chaves[obj.Parent]))
		end

		table.insert(saida, "\t},")
	end

	table.insert(saida, "}")

	-- Aplica as propriedades primeiro e o Parent depois
	table.insert(saida, [[

for chave, props in Primary do
	for prop, val in props do
		if prop ~= "Parent" then
			Root[chave][prop] = val
		end
	end
end

for chave, props in Primary do
	if props.Parent then
		Root[chave].Parent = props.Parent
	end
end
]])

	table.insert(saida, "return Root." .. chaves[raiz])

	return table.concat(saida, "\n")
end

return Serializer