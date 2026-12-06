-- Utilities/RichText.lua
-- MiniMessage-to-RichText converter with bounded LRU-style cache.

local RichText = {}

local MiniMessageColors = {
	black = "#000000",
	dark_blue = "#0000AA",
	dark_green = "#00AA00",
	dark_aqua = "#00AAAA",
	dark_red = "#AA0000",
	dark_purple = "#AA00AA",
	gold = "#FFAA00",
	gray = "#AAAAAA",
	grey = "#AAAAAA",
	dark_gray = "#555555",
	dark_grey = "#555555",
	blue = "#5555FF",
	green = "#55FF55",
	aqua = "#55FFFF",
	cyan = "#55FFFF",
	red = "#FF5555",
	light_purple = "#FF55FF",
	magenta = "#FF55FF",
	yellow = "#FFFF55",
	white = "#FFFFFF",
	reset = "#FFFFFF",
	orange = "#FFAA00",
	pink = "#FF55FF",
	lime = "#55FF55",
	brown = "#AA5500",
}

local SortedColorNames = {}
for colorName in pairs(MiniMessageColors) do
	table.insert(SortedColorNames, colorName)
end
table.sort(SortedColorNames, function(a, b)
	return #a > #b
end)

local Cache = {}
local CacheCount = 0
local MAX_CACHE = 256

local function hexToRgb(hex)
	hex = hex:gsub("#", "")
	local r = tonumber("0x" .. hex:sub(1, 2)) or 255
	local g = tonumber("0x" .. hex:sub(3, 4)) or 255
	local b = tonumber("0x" .. hex:sub(5, 6)) or 255
	return r, g, b
end

local function rgbToHex(r, g, b)
	return string.format("#%02X%02X%02X", math.floor(r), math.floor(g), math.floor(b))
end

local function interpolateColor(c1, c2, t)
	local r1, g1, b1 = hexToRgb(c1)
	local r2, g2, b2 = hexToRgb(c2)
	return rgbToHex(r1 + (r2 - r1) * t, g1 + (g2 - g1) * t, b1 + (b2 - b1) * t)
end

function RichText.HasMiniMessageTags(text)
	if type(text) ~= "string" or not text:find("<", 1, true) then
		return false
	end
	if text:match('<font color="[^"]+">') then
		return false
	end
	return text:match("<%w+>") ~= nil
		or text:match("<color:") ~= nil
		or text:match("<#%x%x%x%x%x%x>") ~= nil
		or text:match("<gradient:") ~= nil
		or text:match("<reset>") ~= nil
		or text:match("<br%s*/?>") ~= nil
		or text:match("</%w+>") ~= nil
		or text:match("</color>") ~= nil
end

function RichText.MiniMessageToRichText(text)
	if type(text) ~= "string" or text == "" then
		return text
	end
	if not text:find("<", 1, true) then
		return text
	end
	if Cache[text] ~= nil then
		return Cache[text]
	end

	local result = text
	result = result:gsub("<br%s*/?>", "\n")
	result = result:gsub("<nl>", "\n")
	result = result:gsub("<newline>", "\n")
	result = result:gsub("<reset>", "</font></b></i></u></s>")
	result = result:gsub("<obfuscated>(.-)</obfuscated>", "%1")
	result = result:gsub("</?obfuscated>", "")

	for _ = 1, 8 do
		local newResult = result:gsub("<gradient:([^>]+)>(.-)</gradient>", function(colorsStr, content)
			local colors = {}
			for colorMatch in colorsStr:gmatch("(#%x%x%x%x%x%x)") do
				table.insert(colors, colorMatch)
			end
			if #colors == 0 then
				for colorMatch in colorsStr:gmatch("(%x%x%x%x%x%x)") do
					table.insert(colors, "#" .. colorMatch)
				end
			end
			if #colors == 0 then
				return content
			elseif #colors == 1 then
				return '<font color="' .. colors[1] .. '">' .. content .. "</font>"
			end

			local cleanText = content:gsub("<[^>]+>", "")
			local textLength = #cleanText
			if textLength == 0 then
				return content
			elseif textLength == 1 then
				return '<font color="' .. colors[1] .. '">' .. content .. "</font>"
			end

			local function getGradientColor(t)
				t = math.clamp(t, 0, 1)
				if #colors == 2 then
					return interpolateColor(colors[1], colors[2], t)
				end
				local numSegments = #colors - 1
				local segmentSize = 1 / numSegments
				local segmentIndex = math.min(numSegments - 1, math.floor(t / segmentSize))
				local segmentStart = segmentIndex * segmentSize
				local segmentT = math.clamp((t - segmentStart) / segmentSize, 0, 1)
				return interpolateColor(colors[segmentIndex + 1], colors[segmentIndex + 2], segmentT)
			end

			local parts = {}
			local pos = 1
			local charIndex = 0
			while pos <= #content do
				if content:sub(pos, pos) == "<" then
					local tagEnd = content:find(">", pos, true)
					if tagEnd then
						table.insert(parts, { type = "tag", value = content:sub(pos, tagEnd) })
						pos = tagEnd + 1
					else
						table.insert(parts, { type = "char", value = content:sub(pos, pos), index = charIndex })
						charIndex = charIndex + 1
						pos = pos + 1
					end
				else
					table.insert(parts, { type = "char", value = content:sub(pos, pos), index = charIndex })
					charIndex = charIndex + 1
					pos = pos + 1
				end
			end

			local out = {}
			local currentSeg = ""
			local currentColor = nil
			for _, part in ipairs(parts) do
				if part.type == "tag" then
					if currentSeg ~= "" and currentColor then
						table.insert(out, '<font color="' .. currentColor .. '">' .. currentSeg .. "</font>")
						currentSeg = ""
						currentColor = nil
					end
					table.insert(out, part.value)
				else
					local t = part.index / math.max(1, textLength - 1)
					local charColor = getGradientColor(t)
					if currentColor == charColor then
						currentSeg = currentSeg .. part.value
					else
						if currentSeg ~= "" and currentColor then
							table.insert(out, '<font color="' .. currentColor .. '">' .. currentSeg .. "</font>")
						end
						currentSeg = part.value
						currentColor = charColor
					end
				end
			end
			if currentSeg ~= "" and currentColor then
				table.insert(out, '<font color="' .. currentColor .. '">' .. currentSeg .. "</font>")
			end

			return table.concat(out)
		end)
		if newResult == result then
			break
		end
		result = newResult
	end

	result = result:gsub("<color:(#%x%x%x%x%x%x)>(.-)</color>", '<font color="%1">%2</font>')
	result = result:gsub("<color:(#%x%x%x%x%x%x)>", '<font color="%1">')
	result = result:gsub("<color:(%x%x%x%x%x%x)>(.-)</color>", '<font color="#%1">%2</font>')
	result = result:gsub("<color:(%x%x%x%x%x%x)>", '<font color="#%1">')
	result = result:gsub("</color>", "</font>")

	result = result:gsub("<(#%x%x%x%x%x%x)>(.-)</#%x%x%x%x%x%x>", '<font color="%1">%2</font>')
	result = result:gsub("<(#%x%x%x%x%x%x)>", '<font color="%1">')
	result = result:gsub("</(#%x%x%x%x%x%x)>", "</font>")

	for _, colorName in ipairs(SortedColorNames) do
		local hexColor = MiniMessageColors[colorName]
		result = result:gsub("<" .. colorName .. ">(.-)</" .. colorName .. ">", '<font color="' .. hexColor .. '">%1</font>')
		result = result:gsub("<" .. colorName .. ">", '<font color="' .. hexColor .. '">')
		result = result:gsub("</" .. colorName .. ">", "</font>")
	end

	result = result:gsub("<bold>(.-)</bold>", "<b>%1</b>")
	result = result:gsub("<bold>", "<b>"):gsub("</bold>", "</b>")
	result = result:gsub("<italic>(.-)</italic>", "<i>%1</i>")
	result = result:gsub("<italic>", "<i>"):gsub("</italic>", "</i>")
	result = result:gsub("<underlined?>(.-)</underlined?>", "<u>%1</u>")
	result = result:gsub("<underlined?>", "<u>"):gsub("</underlined?>", "</u>")
	result = result:gsub("<strikethrough>(.-)</strikethrough>", "<s>%1</s>")
	result = result:gsub("<strike>(.-)</strike>", "<s>%1</s>")
	result = result:gsub("<strikethrough>", "<s>"):gsub("</strikethrough>", "</s>")
	result = result:gsub("<strike>", "<s>"):gsub("</strike>", "</s>")
	result = result:gsub('<font color="[^"]+"></font>', "")

	if CacheCount >= MAX_CACHE then
		Cache = {}
		CacheCount = 0
	end
	Cache[text] = result
	CacheCount = CacheCount + 1

	return result
end

return RichText
