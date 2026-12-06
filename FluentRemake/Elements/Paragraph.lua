-- Elements/Paragraph.lua
local ElementBase = require(script.Parent.Parent.Components.ElementBase)

local Paragraph = {}
Paragraph.__type = "Paragraph"

function Paragraph.new(context, config)
	config = config or {}
	config.Content = config.Content or ""

	local paragraph = ElementBase(config.Title, config.Content, context.Container, false, config, context)
	paragraph.Frame.BackgroundTransparency = 0.92
	paragraph.Border.Transparency = 0.6
	paragraph.Elements = paragraph

	return paragraph
end

return Paragraph
