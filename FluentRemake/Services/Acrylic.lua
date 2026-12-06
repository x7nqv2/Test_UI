-- Services/Acrylic.lua
-- Safe AcrylicBlur, AcrylicPaint, and DepthOfFieldEffect lifecycle manager.

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

local Creator = require(script.Parent.Parent.Components.Creator)
local Cleanup = require(script.Parent.Parent.Core.Cleanup)
local MathUtils = require(script.Parent.Parent.Utilities.MathUtils)

local Acrylic = {
	_initialized = false,
	_baseEffect = nil,
	_depthOfFieldDefaults = {},
	_blurFolder = nil,
	_folderScope = Cleanup.new(),
}

local function getBlurFolder()
	if Acrylic._blurFolder and Acrylic._blurFolder.Parent then
		return Acrylic._blurFolder
	end

	local folder = Instance.new("Folder")
	folder.Name = "FluentBlur"

	local function attach()
		local cam = Workspace.CurrentCamera
		if cam and folder.Parent ~= cam then
			folder.Parent = cam
		end
	end

	attach()
	Acrylic._folderScope:Clean()
	Acrylic._folderScope:AddSignal(Workspace:GetPropertyChangedSignal("CurrentCamera"), attach)
	Acrylic._blurFolder = folder
	return folder
end

local function viewportPointToWorld(location, distance)
	local cam = Workspace.CurrentCamera
	if not cam then
		return Vector3.new(0, 0, 0)
	end
	local unitRay = cam:ScreenPointToRay(location.X, location.Y)
	return unitRay.Origin + unitRay.Direction * distance
end

local function getOffset()
	local cam = Workspace.CurrentCamera
	local viewportSizeY = cam and cam.ViewportSize.Y or 1080
	return MathUtils.Map(viewportSizeY, 0, 2560, 8, 56)
end

local function createAcrylicPart()
	return Creator.New("Part", {
		Name = "Body",
		Color = Color3.new(0, 0, 0),
		Material = Enum.Material.Glass,
		Size = Vector3.new(1, 1, 0),
		Anchored = true,
		CanCollide = false,
		Locked = true,
		CastShadow = false,
		Transparency = 0.98,
	}, {
		Creator.New("SpecialMesh", {
			Name = "Mesh",
			MeshType = Enum.MeshType.Brick,
			Offset = Vector3.new(0, 0, -0.000001),
		}),
	})
end

function Acrylic.AcrylicBlur(distance)
	distance = distance or 0.001
	local blurScope = Cleanup.new()
	local positions = {
		topLeft = Vector2.new(),
		topRight = Vector2.new(),
		bottomRight = Vector2.new(),
	}

	local model = createAcrylicPart()
	model.Parent = getBlurFolder()
	blurScope:Add(model)

	local function render()
		local cam = Workspace.CurrentCamera
		if not cam or not model.Parent then
			return
		end
		local cf = cam.CFrame
		local topLeft3D = viewportPointToWorld(positions.topLeft, distance)
		local topRight3D = viewportPointToWorld(positions.topRight, distance)
		local bottomRight3D = viewportPointToWorld(positions.bottomRight, distance)

		local width = (topRight3D - topLeft3D).Magnitude
		local height = (topRight3D - bottomRight3D).Magnitude

		model.CFrame = CFrame.fromMatrix((topLeft3D + bottomRight3D) / 2, cf.XVector, cf.YVector, cf.ZVector)
		local mesh = model:FindFirstChild("Mesh")
		if mesh then
			mesh.Scale = Vector3.new(width, height, 0)
		end
	end

	local function updateFromFrame(rbx)
		local offset = getOffset()
		local size = rbx.AbsoluteSize - Vector2.new(offset, offset)
		local pos = rbx.AbsolutePosition + Vector2.new(offset / 2, offset / 2)
		positions.topLeft = pos
		positions.topRight = pos + Vector2.new(size.X, 0)
		positions.bottomRight = pos + size
		task.spawn(render)
	end

	local function bindCamera()
		local cam = Workspace.CurrentCamera
		if not cam then
			return
		end
		blurScope:AddSignal(cam:GetPropertyChangedSignal("CFrame"), render)
		blurScope:AddSignal(cam:GetPropertyChangedSignal("ViewportSize"), render)
		blurScope:AddSignal(cam:GetPropertyChangedSignal("FieldOfView"), render)
		task.spawn(render)
	end

	bindCamera()
	blurScope:AddSignal(Workspace:GetPropertyChangedSignal("CurrentCamera"), bindCamera)

	local comp = Creator.New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
	})

	blurScope:AddSignal(comp:GetPropertyChangedSignal("AbsolutePosition"), function()
		updateFromFrame(comp)
	end)
	blurScope:AddSignal(comp:GetPropertyChangedSignal("AbsoluteSize"), function()
		updateFromFrame(comp)
	end)

	local Blur = {
		Frame = comp,
		Model = model,
		Scope = blurScope,
	}

	function Blur.AddParent(parent)
		if not parent then
			return
		end
		blurScope:AddSignal(parent:GetPropertyChangedSignal("Visible"), function()
			Blur.SetVisibility(parent.Visible)
		end)
		blurScope:AddSignal(parent.Destroying, function()
			Blur.Destroy()
		end)
	end

	function Blur.SetVisibility(value)
		if model and model.Parent then
			model.Transparency = value and 0.98 or 1
		end
	end

	function Blur.Destroy()
		blurScope:Destroy()
	end

	return Blur
end

function Acrylic.AcrylicPaint(useAcrylic)
	local New = Creator.New
	local paint = {}

	paint.Frame = New("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 0.9,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
	}, {
		New("ImageLabel", {
			Image = "rbxassetid://8992230677",
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(Vector2.new(99, 99), Vector2.new(99, 99)),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.new(1, 120, 1, 116),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			BackgroundTransparency = 1,
			ImageColor3 = Color3.fromRGB(0, 0, 0),
			ImageTransparency = 0.7,
		}),
		New("UICorner", { CornerRadius = UDim.new(0, 8) }),
		New("Frame", {
			BackgroundTransparency = 0.45,
			Size = UDim2.fromScale(1, 1),
			Name = "Background",
			ThemeTag = { BackgroundColor3 = "AcrylicMain" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 8) }),
		}),
		New("Frame", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.4,
			Size = UDim2.fromScale(1, 1),
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 8) }),
			New("UIGradient", {
				Rotation = 90,
				ThemeTag = { Color = "AcrylicGradient" },
			}),
		}),
		New("ImageLabel", {
			Image = "rbxassetid://9968344105",
			ImageTransparency = 0.98,
			ScaleType = Enum.ScaleType.Tile,
			TileSize = UDim2.new(0, 128, 0, 128),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 8) }),
		}),
		New("ImageLabel", {
			Image = "rbxassetid://9968344227",
			ImageTransparency = 0.9,
			ScaleType = Enum.ScaleType.Tile,
			TileSize = UDim2.new(0, 128, 0, 128),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ThemeTag = { ImageTransparency = "AcrylicNoise" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 8) }),
		}),
		New("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 2,
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 8) }),
			New("UIStroke", {
				Transparency = 0.5,
				Thickness = 1,
				ThemeTag = { Color = "AcrylicBorder" },
			}),
		}),
	})

	if useAcrylic then
		local blur = Acrylic.AcrylicBlur()
		blur.Frame.Parent = paint.Frame
		paint.Model = blur.Model
		paint.AddParent = blur.AddParent
		paint.SetVisibility = blur.SetVisibility
		paint.Destroy = blur.Destroy
	else
		paint.Destroy = function() end
	end

	return paint
end

function Acrylic.init()
	if Acrylic._initialized then
		Acrylic.Enable()
		return
	end
	Acrylic._initialized = true

	local baseEffect = Instance.new("DepthOfFieldEffect")
	baseEffect.Name = "FluentAcrylicDOF"
	baseEffect.FarIntensity = 0
	baseEffect.InFocusRadius = 0.1
	baseEffect.NearIntensity = 1
	Acrylic._baseEffect = baseEffect
	Acrylic._depthOfFieldDefaults = {}

	local function register(object)
		if object:IsA("DepthOfFieldEffect") and object ~= baseEffect then
			Acrylic._depthOfFieldDefaults[object] = { enabled = object.Enabled }
		end
	end

	for _, child in ipairs(Lighting:GetChildren()) do
		register(child)
	end
	if Workspace.CurrentCamera then
		for _, child in ipairs(Workspace.CurrentCamera:GetChildren()) do
			register(child)
		end
	end

	Acrylic.Enable()
end

function Acrylic.Enable()
	if not Acrylic._baseEffect then
		return
	end
	for effect in pairs(Acrylic._depthOfFieldDefaults) do
		if effect and effect.Parent then
			effect.Enabled = false
		end
	end
	Acrylic._baseEffect.Parent = Lighting
end

function Acrylic.Disable()
	for effect, data in pairs(Acrylic._depthOfFieldDefaults) do
		if effect and effect.Parent then
			effect.Enabled = data.enabled
		end
	end
	if Acrylic._baseEffect then
		Acrylic._baseEffect.Parent = nil
	end
end

function Acrylic.Destroy()
	Acrylic.Disable()
	if Acrylic._baseEffect then
		Acrylic._baseEffect:Destroy()
		Acrylic._baseEffect = nil
	end
	Acrylic._folderScope:Clean()
	if Acrylic._blurFolder then
		Acrylic._blurFolder:Destroy()
		Acrylic._blurFolder = nil
	end
	Acrylic._initialized = false
	Acrylic._depthOfFieldDefaults = {}
end

return Acrylic
