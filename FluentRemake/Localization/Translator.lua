-- Localization/Translator.lua
-- Extensible multi-language translator with English ("en") as default and live UI bindings.

local SignalModule = require(script.Parent.Parent.Core.Signal)

local Translator = {
	CurrentLanguage = "en",
	OnLanguageChanged = SignalModule.Signal.new(),
	_bindings = setmetatable({}, { __mode = "k" }),
	_languages = {
		en = "English",
		vi = "Tiếng Việt",
	},
	_dictionaries = {
		en = {
			["Search..."] = "Search...",
			["Select All"] = "Select All",
			["Clear"] = "Clear",
			["Tap again to confirm"] = "Tap again to confirm",
			["Tap again to overwrite"] = "Tap again to overwrite",
			["Interface"] = "Interface",
			["Theme"] = "Theme",
			["Changes the interface theme."] = "Changes the interface theme.",
			["Acrylic"] = "Acrylic",
			["The blurred background requires graphic quality 8+"] = "The blurred background requires graphic quality 8+",
			["Window Transparency"] = "Window Transparency",
			["Adjusts the window transparency."] = "Adjusts the window transparency.",
			["Minimize Bind"] = "Minimize Bind",
			["UI Scale"] = "UI Scale",
			["Resize the interface for Mobile or PC."] = "Resize the interface for Mobile or PC.",
			["Custom Accent"] = "Custom Accent",
			["Override the theme accent color."] = "Override the theme accent color.",
			["Reset Accent Color"] = "Reset Accent Color",
			["Restore the selected theme's default accent."] = "Restore the selected theme's default accent.",
			["Floating Status HUD"] = "Floating Status HUD",
			["Show draggable FPS/Ping watermark."] = "Show draggable FPS/Ping watermark.",
			["Language"] = "Language",
			["Changes the interface language."] = "Changes the interface language.",
			["Quick Config"] = "Quick Config",
			["1-tap select, load, or save config."] = "1-tap select, load, or save config.",
			["Quick Load"] = "Quick Load",
			["Quick Save"] = "Quick Save",
			["Refresh Quick List"] = "Refresh Quick List",
			["Configuration"] = "Configuration",
			["Config name"] = "Config name",
			["Config list"] = "Config list",
			["Create config"] = "Create config",
			["Load config"] = "Load config",
			["Overwrite config"] = "Overwrite config",
			["Delete config"] = "Delete config",
			["Refresh list"] = "Refresh list",
			["Set as autoload"] = "Set as autoload",
		},
		vi = {
			["Search..."] = "Tìm kiếm...",
			["Select All"] = "Chọn tất cả",
			["Clear"] = "Bỏ chọn",
			["Tap again to confirm"] = "Chạm lại để xác nhận",
			["Tap again to overwrite"] = "Chạm lại để ghi đè",
			["Interface"] = "Giao diện",
			["Theme"] = "Chủ đề (Theme)",
			["Changes the interface theme."] = "Thay đổi màu sắc giao diện.",
			["Acrylic"] = "Hiệu ứng mờ (Acrylic)",
			["The blurred background requires graphic quality 8+"] = "Nền mờ yêu cầu đồ họa mức 8+",
			["Window Transparency"] = "Độ trong suốt cửa sổ",
			["Adjusts the window transparency."] = "Điều chỉnh độ trong suốt của cửa sổ.",
			["Minimize Bind"] = "Phím thu gọn",
			["UI Scale"] = "Tỷ lệ giao diện",
			["Resize the interface for Mobile or PC."] = "Phóng to/thu nhỏ UI cho Mobile hoặc PC.",
			["Custom Accent"] = "Màu nhấn tùy chỉnh",
			["Override the theme accent color."] = "Tự chọn màu nhấn cho giao diện.",
			["Reset Accent Color"] = "Đặt lại màu nhấn",
			["Restore the selected theme's default accent."] = "Khôi phục màu nhấn mặc định của theme.",
			["Floating Status HUD"] = "Thanh trạng thái nổi",
			["Show draggable FPS/Ping watermark."] = "Hiện thanh FPS/Ping kéo thả được.",
			["Language"] = "Ngôn ngữ",
			["Changes the interface language."] = "Thay đổi ngôn ngữ giao diện.",
			["Quick Config"] = "Cấu hình nhanh",
			["1-tap select, load, or save config."] = "Chọn, tải hoặc lưu nhanh chỉ 1 chạm.",
			["Quick Load"] = "Tải nhanh",
			["Quick Save"] = "Lưu nhanh",
			["Refresh Quick List"] = "Làm mới danh sách",
			["Configuration"] = "Quản lý cấu hình",
			["Config name"] = "Tên cấu hình",
			["Config list"] = "Danh sách cấu hình",
			["Create config"] = "Tạo cấu hình",
			["Load config"] = "Tải cấu hình",
			["Overwrite config"] = "Ghi đè cấu hình",
			["Delete config"] = "Xóa cấu hình",
			["Refresh list"] = "Làm mới danh sách",
			["Set as autoload"] = "Đặt tự động tải",
		},
	},
}

function Translator.AddTranslations(langCode, dictTable, displayName)
	if type(langCode) ~= "string" or langCode == "" or type(dictTable) ~= "table" then
		return false
	end
	local code = langCode:lower()
	if not Translator._dictionaries[code] then
		Translator._dictionaries[code] = {}
	end
	if type(displayName) == "string" and displayName ~= "" then
		Translator._languages[code] = displayName
	elseif not Translator._languages[code] then
		Translator._languages[code] = code:upper()
	end
	for k, v in pairs(dictTable) do
		if type(k) == "string" and type(v) == "string" then
			Translator._dictionaries[code][k] = v
		end
	end
	if code == Translator.CurrentLanguage then
		Translator.RefreshBindings()
	end
	return true
end

function Translator.GetLanguages()
	local list = {}
	for code in pairs(Translator._dictionaries) do
		table.insert(list, code)
	end
	table.sort(list, function(a, b)
		if a == "en" then
			return true
		end
		if b == "en" then
			return false
		end
		return a < b
	end)
	return list
end

function Translator.GetLanguage()
	return Translator.CurrentLanguage
end

function Translator.SetLanguage(langCode)
	if type(langCode) ~= "string" or langCode == "" then
		return false
	end
	local code = langCode:lower()
	if not Translator._dictionaries[code] then
		return false
	end
	if Translator.CurrentLanguage ~= code then
		Translator.CurrentLanguage = code
		Translator.RefreshBindings()
		Translator.OnLanguageChanged:Fire(code)
	end
	return true
end

function Translator.T(key, ...)
	if type(key) ~= "string" then
		return tostring(key or "")
	end
	local dict = Translator._dictionaries[Translator.CurrentLanguage]
	local fallback = Translator._dictionaries.en
	local text = (dict and dict[key]) or (fallback and fallback[key]) or key
	if select("#", ...) > 0 then
		local ok, formatted = pcall(string.format, text, ...)
		if ok then
			return formatted
		end
	end
	return text
end

function Translator.BindProperty(instance, propName, key)
	if not instance or type(propName) ~= "string" or type(key) ~= "string" then
		return
	end
	local entry = Translator._bindings[instance]
	if not entry then
		entry = {}
		Translator._bindings[instance] = entry
		if typeof(instance) == "Instance" then
			instance.Destroying:Connect(function()
				Translator._bindings[instance] = nil
			end)
		end
	end
	entry[propName] = key
	pcall(function()
		instance[propName] = Translator.T(key)
	end)
end

function Translator.RefreshBindings()
	for instance, props in pairs(Translator._bindings) do
		if typeof(instance) == "Instance" then
			for propName, key in pairs(props) do
				pcall(function()
					instance[propName] = Translator.T(key)
				end)
			end
		else
			Translator._bindings[instance] = nil
		end
	end
end

return Translator
