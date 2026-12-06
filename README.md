# FluentRemake

**FluentRemake** (`v2.0.0`) là bộ thư viện Roblox Luau UI Framework được tái cấu trúc theo kiến trúc module hóa, tương thích tốt cho cả **PC** và **Mobile** (chuột + cảm ứng), tối ưu bộ nhớ và hỗ trợ đóng gói thành một file duy nhất (`FluentRemake.lua`) để chạy qua `loadstring`.

---

## Tính năng chính

- **Kiến trúc Module rõ ràng & dọn dẹp bộ nhớ (`Cleanup`):** Tách biệt `Core`, `Utilities`, `Themes`, `Services`, `Components`, `Elements`; tự động ngắt kết nối và giải phóng tài nguyên khi đóng/hủy UI.
- **Tối ưu Mobile & PC:** Hỗ trợ kéo/thả và kéo thanh trượt bằng cả chuột lẫn cảm ứng, tự giới hạn kích thước cửa sổ theo viewport, có nút thu/mở nổi (`CreateMinimizer`) và chỉnh tỷ lệ giao diện **UI Scale (`0.6x` – `1.4x`)**.
- **20 Theme cài sẵn + Custom Accent:** Bao gồm `Dark`, `Light`, `Glass`, v.v., hỗ trợ đổi màu nhấn (`Accent`) tùy chỉnh và lưu cài đặt qua `InterfaceManager`.
- **Floating Status HUD (`CreateWatermark`):** Thanh trạng thái nổi kéo thả được, hiển thị FPS, Ping và trạng thái tùy chỉnh.
- **Tooltip (`?`) dùng chung:** Gắn `Tooltip = "..."` vào bất kỳ element nào để hiển thị chú thích khi rê chuột (PC) hoặc chạm (Mobile).
- **Tìm kiếm & Điều khiển nhanh:**
  - Thanh tìm kiếm toàn cục trong `Window` (`SearchService`) hỗ trợ tìm kiếm qua Tab, SubTab và Section.
  - `Dropdown` hỗ trợ tìm kiếm (`Search = true`) và nút `Select All` / `Clear` cho chế độ chọn nhiều (`Multi = true`).
- **MiniMessage RichText:** Hỗ trợ định dạng `<green>`, `<yellow>`, `<red>`, `<b>`, `<gradient:#HEX1:#HEX2>` trong `Paragraph` và tiêu đề.
- **Quản lý cấu hình (`SaveManager` & `InterfaceManager`):** Lưu/tải/xóa/tự động tải (`Autoload`) config và thanh `BuildQuickConfigBar` thao tác nhanh 1 chạm.

---

## Cài đặt & Sử dụng nhanh

Chạy trực tiếp từ GitHub Raw bằng `loadstring`:

```lua
local Fluent, SaveManager, InterfaceManager, IsMobile = loadstring(
	game:HttpGet("https://raw.githubusercontent.com/x7nqv2/Test_UI/main/FluentRemake.lua")
)()

local Window = Fluent:CreateWindow({
	Title = "FluentRemake",
	SubTitle = IsMobile and "Mobile" or "PC",
	TabWidth = 160,
	Size = UDim2.fromOffset(580, 460),
	Acrylic = false,
	Theme = "Dark",
	MinimizeKey = Enum.KeyCode.LeftControl,
	Search = true,
})

local MainTab = Window:AddTab({ Title = "Main", Icon = "home" })
local Section = MainTab:AddSection("Demo", "sparkles")

Section:AddToggle("DemoToggle", {
	Title = "Example Toggle",
	Default = false,
	Tooltip = "Bật hoặc tắt tính năng mẫu",
	Callback = function(value)
		print("Toggle:", value)
	end,
})

Section:AddButton({
	Title = "Safe Confirm Button",
	Confirm = true,
	ConfirmText = "Tap again to confirm!",
	Callback = function()
		Fluent:Notify({
			Title = "FluentRemake",
			Content = "Đã xác nhận!",
			Duration = 3,
		})
	end,
})

Window:SelectTab(1)
```

---

## Danh sách Elements hỗ trợ

| Element | Hàm gọi | Mô tả ngắn |
| :--- | :--- | :--- |
| **Button** | `:AddButton(config)` | Nút bấm, hỗ trợ `Confirm = true` (bấm 2 lần xác nhận) |
| **Toggle** | `:AddToggle(idx, config)` | Công tắc bật/tắt |
| **Slider** | `:AddSlider(idx, config)` | Thanh kéo giá trị số (chuột + cảm ứng) |
| **Dropdown** | `:AddDropdown(idx, config)` | Chọn 1 hoặc nhiều (`Multi`), có ô tìm kiếm + `Select All`/`Clear` |
| **Input** | `:AddInput(idx, config)` | Ô nhập văn bản / số |
| **Keybind** | `:AddKeybind(idx, config)` | Gán phím tắt (`Toggle`, `Hold`, `Always`), hỗ trợ `Escape` để huỷ |
| **Colorpicker** | `:AddColorpicker(idx, config)` | Chọn màu RGB/HSV và độ trong suốt |
| **Paragraph** | `:AddParagraph(config)` | Đoạn văn bản hỗ trợ MiniMessage RichText |
| **Status** | `:AddStatus(idx, config)` | Thẻ trạng thái kèm chấm màu (`:SetStatus(text, colorOrPreset)`) |
| **ProgressBar** | `:AddProgressBar(idx, config)` | Thanh tiến trình có animation (`:SetValue(val, max)`) |
| **Image** | `:AddImage(idx, config)` | Hiển thị ảnh asset hoặc avatar theo `UserId` |

---

## Cấu trúc thư mục

```text
├── FluentRemake.lua              # File build gộp 40 modules để chạy loadstring
└── FluentRemake/
    ├── init.lua                  # Entry point xuất Library, SaveManager, InterfaceManager
    ├── build.py                  # Script Python đóng gói toàn bộ thành FluentRemake.lua
    ├── Core/                     # Environment, Signal, Cleanup, Flipper, Logger
    ├── Utilities/                # MathUtils, RichText, Icons
    ├── Themes/                   # Presets (20 themes), ThemeRegistry
    ├── Services/                 # Acrylic, SearchService, SaveManager, InterfaceManager
    ├── Components/               # Window, Tab, Section, TitleBar, Dialog, Notification, Minimizer, Watermark, Tooltip, Creator, Assets, ElementBase
    └── Elements/                 # Button, Toggle, Slider, Dropdown, Input, Keybind, Colorpicker, Paragraph, Status, ProgressBar, Image
```

---

## Đóng gói lại (Build)

Nếu bạn chỉnh sửa mã nguồn trong thư mục `FluentRemake/`, hãy chạy lệnh sau để cập nhật lại `FluentRemake.lua`:

```bash
python3 FluentRemake/build.py
```
