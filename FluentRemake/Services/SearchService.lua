-- Services/SearchService.lua
-- Structured search indexing and filtering across Tabs, SubTabs, Sections, and Elements.

local SearchService = {}
SearchService.__index = SearchService

function SearchService.new()
	return setmetatable({
		Elements = {},
		Sections = {},
		ScrollFrames = {},
	}, SearchService)
end

local function normalizeText(text)
	if text == nil then
		return ""
	end
	local s = tostring(text)
	s = s:gsub("<[^>]+>", "")
	s = s:gsub("^%s+", ""):gsub("%s+$", ""):gsub("%s+", " ")
	return s:lower()
end

local function checkMatch(text, query)
	if query == "" then
		return true
	end
	local norm = normalizeText(text)
	if norm == "" then
		return false
	end
	if query:find("%s", 1) then
		for word in query:gmatch("%S+") do
			if not norm:find(word, 1, true) then
				return false
			end
		end
		return true
	end
	return norm:find(query, 1, true) ~= nil
end

local function collectDescendantText(root)
	local texts = {}
	local function walk(obj)
		if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
			if obj.Text and obj.Text ~= "" then
				table.insert(texts, obj.Text)
			end
		end
		for _, child in ipairs(obj:GetChildren()) do
			walk(child)
		end
	end
	walk(root)
	return texts
end

function SearchService:RegisterScrollFrame(scrollFrame)
	if scrollFrame then
		self.ScrollFrames[scrollFrame] = true
	end
end

function SearchService:RegisterSection(sectionRoot, sectionContainer, title, scrollFrame)
	if not sectionRoot then
		return nil
	end
	local entry = {
		Root = sectionRoot,
		Container = sectionContainer,
		Title = tostring(title or ""),
		ScrollFrame = scrollFrame,
	}
	self.Sections[sectionRoot] = entry
	if scrollFrame then
		self.ScrollFrames[scrollFrame] = true
	end
	return entry
end

function SearchService:RegisterElement(elementFrame, title, elementType, description)
	if not elementFrame then
		return
	end
	local sectionEntry = nil
	local parent = elementFrame.Parent
	while parent do
		if self.Sections[parent] then
			sectionEntry = self.Sections[parent]
			break
		end
		parent = parent.Parent
	end

	self.Elements[elementFrame] = {
		Frame = elementFrame,
		Title = tostring(title or ""),
		Type = elementType or "Element",
		Description = tostring(description or ""),
		Section = sectionEntry,
	}
end

function SearchService:UpdateElement(elementFrame, fields)
	local entry = self.Elements[elementFrame]
	if not entry then
		return
	end
	if fields.Title ~= nil then
		entry.Title = tostring(fields.Title)
	end
	if fields.Description ~= nil then
		entry.Description = tostring(fields.Description)
	end
end

function SearchService:Filter(searchTerm)
	local query = normalizeText(searchTerm)

	local matchedSections = {}
	if query ~= "" then
		for sectionRoot, secData in pairs(self.Sections) do
			if sectionRoot and sectionRoot.Parent and checkMatch(secData.Title, query) then
				matchedSections[sectionRoot] = true
			end
		end
	end

	for frame, data in pairs(self.Elements) do
		if not frame or not frame.Parent then
			self.Elements[frame] = nil
		elseif data.Type ~= "Section" then
			if query == "" then
				frame.Visible = true
			else
				local matched = checkMatch(data.Title, query) or checkMatch(data.Description, query)
				if not matched and data.Section and matchedSections[data.Section.Root] then
					matched = true
				end
				if not matched then
					for _, txt in ipairs(collectDescendantText(frame)) do
						if checkMatch(txt, query) then
							matched = true
							break
						end
					end
				end
				frame.Visible = matched
			end
		end
	end

	for sectionRoot, secData in pairs(self.Sections) do
		if not sectionRoot or not sectionRoot.Parent then
			self.Sections[sectionRoot] = nil
		else
			local container = secData.Container
			local hasVisibleChild = false
			if container then
				for _, child in ipairs(container:GetChildren()) do
					if child:IsA("GuiObject") and child.Visible then
						hasVisibleChild = true
						break
					end
				end
			end

			local showSection = (query == "") or hasVisibleChild or (matchedSections[sectionRoot] == true)
			sectionRoot.Visible = showSection

			if container then
				local layout = container:FindFirstChildOfClass("UIListLayout")
				if layout then
					local contentY = showSection and layout.AbsoluteContentSize.Y or 0
					container.Size = UDim2.new(1, 0, 0, contentY)
					sectionRoot.Size = UDim2.new(1, 0, 0, showSection and (contentY + 25) or 0)
				end
			end
		end
	end

	for scrollFrame in pairs(self.ScrollFrames) do
		if not scrollFrame or not scrollFrame.Parent then
			self.ScrollFrames[scrollFrame] = nil
		else
			local layout = scrollFrame:FindFirstChildOfClass("UIListLayout")
			if layout then
				local padding = scrollFrame:FindFirstChildOfClass("UIPadding")
				local pTop = padding and padding.PaddingTop.Offset or 1
				local pBottom = padding and padding.PaddingBottom.Offset or 1
				scrollFrame.CanvasSize = UDim2.new(0, 0, 0, math.max(0, layout.AbsoluteContentSize.Y + pTop + pBottom))
			end
		end
	end
end

function SearchService:Destroy()
	self.Elements = {}
	self.Sections = {}
	self.ScrollFrames = {}
end

return SearchService
