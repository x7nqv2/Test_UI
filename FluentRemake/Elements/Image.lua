-- Elements/Image.lua
-- Image / Avatar Preview element with optional async UserId thumbnail resolution.

local Players = game:GetService("Players")

local Creator = require(script.Parent.Parent.Components.Creator)
local ElementBase = require(script.Parent.Parent.Components.ElementBase)

local Image = {}
Image.__type = "Image"

function Image.new(context, idx, config)
	if type(idx) == "table" and config == nil then
		config = idx
	end
	assert(config and config.Title, "Image - Missing Title")

	local New = Creator.New
	local imgSize = tonumber(config.ImageSize) or 48
	local base = ElementBase(config.Title, config.Description, context.Container, false, config, context)
	base.LabelHolder.Position = UDim2.fromOffset(imgSize + 20, 0)
	base.LabelHolder.Size = UDim2.new(1, -(imgSize + 32), 0, 0)

	local imgLabel = New("ImageLabel", {
		Image = type(config.Image) == "string" and config.Image or "",
		Size = UDim2.fromOffset(imgSize, imgSize),
		Position = UDim2.new(0, 10, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 0.85,
		ScaleType = Enum.ScaleType.Crop,
		Parent = base.Frame,
		ThemeTag = { BackgroundColor3 = "DropdownFrame" },
	}, {
		New("UICorner", { CornerRadius = UDim.new(0, tonumber(config.CornerRadius) or 8) }),
		New("UIStroke", {
			Transparency = 0.6,
			ThemeTag = { Color = "InElementBorder" },
		}),
	})

	if type(config.UserId) == "number" then
		task.spawn(function()
			local ok, thumb = pcall(function()
				return Players:GetUserThumbnailAsync(config.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
			end)
			if ok and type(thumb) == "string" and imgLabel.Parent then
				imgLabel.Image = thumb
			end
		end)
	end

	local obj = {
		Type = "Image",
		ImageLabel = imgLabel,
		Elements = base,
		Scope = base.Scope,
	}

	function obj:SetImage(assetId)
		imgLabel.Image = tostring(assetId or "")
	end

	function obj:SetTitle(text)
		base:SetTitle(text)
	end

	function obj:SetDesc(text)
		base:SetDesc(text)
	end

	function obj:Destroy()
		base:Destroy()
	end

	return obj
end

return Image
