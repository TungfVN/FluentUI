-- Example cho main lib (Fluent 1.1.0 bản chỉnh) | RightControl: ẩn/hiện
local env = getgenv and getgenv() or _G
if env.Fluent and not env.Fluent.Unloaded then pcall(function() env.Fluent:Destroy() end) end

local Library = loadstring(game:HttpGet("https://pastefy.app/hLd3u8Qw/raw"))()
local SaveManager = loadstring(game:HttpGetAsync("https://raw.githubusercontent.com/ActualMasterOogway/Fluent-Renewed/master/Addons/SaveManager.luau"))()
local InterfaceManager = loadstring(game:HttpGetAsync("https://raw.githubusercontent.com/ActualMasterOogway/Fluent-Renewed/master/Addons/InterfaceManager.luau"))()
local HttpService = game:GetService("HttpService")
local Options = Library.Options
local ready = false -- chặn callback ghi đè cài đặt giao diện đã lưu lúc khởi tạo

local Window = Library:CreateWindow({
    Title = "Fluent Example",
    SubTitle = "v" .. Library.Version,
    TabWidth = 160,
    Size = UDim2.fromOffset(640, 460),
    Acrylic = false,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.RightControl,
})

local Tabs = {
    Home = Window:AddTab({ Title = "Home", Icon = "home" }),
    Main = Window:AddTab({ Title = "Elements", Icon = "layout-grid" }),
    Look = Window:AddTab({ Title = "Appearance", Icon = "palette" }),
    Config = Window:AddTab({ Title = "Config", Icon = "save" }),
}

local function notify(content, sub)
    Library:Notify({ Title = "Example", Content = content, SubContent = sub, Duration = 4 })
end

---------------------------------------------------------------- HOME
local Status = Tabs.Home:AddParagraph({ Title = "Trạng thái", Content = "Đang tải..." })
local started = os.clock()
task.spawn(function()
    while not Library.Unloaded do
        local s = math.floor(os.clock() - started)
        Status:SetDesc(string.format("Người chơi: %s\nĐã chạy: %02d:%02d",
            game:GetService("Players").LocalPlayer.Name, s // 60, s % 60))
        task.wait(1)
    end
end)

Tabs.Home:AddButton({
    Title = "Thông báo",
    Description = "Gửi một notification",
    Callback = function() notify("Xin chào!", "Đây là SubContent") end,
})

Tabs.Home:AddDiscord({
    Title = "Discord Server",
    Description = "Tham gia cộng đồng",
    Link = "", -- dán link discord.gg/... của bạn vào đây
    Button = "Copy Invite",
})

---------------------------------------------------------------- ELEMENTS
local Basic = Tabs.Main:AddSection("Cơ bản")

Basic:AddButton({
    Title = "Dialog",
    Description = "Hộp thoại xác nhận",
    Callback = function()
        Window:Dialog({
            Title = "Xác nhận",
            Content = "Bạn có chắc không?",
            Buttons = {
                { Title = "Có", Callback = function() notify("Đã chọn Có") end },
                { Title = "Không", Callback = function() notify("Đã chọn Không") end },
            },
        })
    end,
})

Basic:AddToggle("MyToggle", {
    Title = "Toggle",
    Description = "Bật/tắt",
    Default = false,
    Callback = function(v) print("Toggle:", v) end,
})

Basic:AddSlider("MySlider", {
    Title = "Slider",
    Description = "Từ 0 đến 100",
    Default = 50, Min = 0, Max = 100, Rounding = 0,
    Callback = function(v) print("Slider:", tonumber(v)) end,
})

Basic:AddSlider("MyDecimal", {
    Title = "Slider số lẻ",
    Default = 2.5, Min = 0, Max = 5, Rounding = 1,
    -- lib có thể trả về chuỗi khi số tròn, nên luôn tonumber
    Callback = function(v) print("Decimal:", tonumber(v)) end,
})

local Select = Tabs.Main:AddSection("Lựa chọn & nhập liệu")
local weapons = { "Melee", "Sword", "Gun", "Fruit" }

Select:AddDropdown("MyDropdown", {
    Title = "Dropdown",
    Values = weapons,
    Default = "Melee",
    Callback = function(v) print("Dropdown:", v) end,
})

local Multi = Select:AddDropdown("MyMulti", {
    Title = "Multi Dropdown",
    Description = "Chọn nhiều mục",
    Values = weapons,
    Multi = true,
    Default = {}, -- multi bắt buộc có Default là bảng
    Callback = function(value)
        local picked = {}
        for _, name in ipairs(weapons) do
            if value[name] then table.insert(picked, name) end
        end
        print("Multi:", table.concat(picked, ", "))
    end,
})
Multi:SetValue({ Melee = true, Sword = true })

Select:AddInput("MyInput", {
    Title = "Input",
    Description = "Nhấn Enter để xác nhận",
    Default = "",
    Placeholder = "Nhập gì đó...",
    Finished = true,
    Callback = function(text) print("Input:", text) end,
})

local Advanced = Tabs.Main:AddSection("Nâng cao")

local Keybind = Advanced:AddKeybind("MyKeybind", {
    Title = "Keybind",
    Mode = "Toggle", -- Always / Toggle / Hold
    Default = "F", -- chuột: MouseLeft / MouseRight
    ChangedCallback = function(key) print("Đổi phím:", key) end,
})
Keybind:OnClick(function() notify("Keybind: " .. tostring(Keybind:GetState())) end)

Advanced:AddColorpicker("MyColor", {
    Title = "Colorpicker",
    Default = Color3.fromRGB(96, 205, 255),
    Callback = function(c) print("Màu:", c) end,
})

Advanced:AddColorpicker("MyAlphaColor", {
    Title = "Colorpicker có độ trong suốt",
    Default = Color3.fromRGB(255, 90, 90),
    Transparency = 0,
})

local bigMade = false
Advanced:AddButton({
    Title = "Dropdown 200 mục",
    Description = "Tạo thêm element khi đang chạy",
    Callback = function()
        if bigMade then return notify("Đã tạo rồi") end
        bigMade = true
        local list = {}
        for i = 1, 200 do list[i] = "Item " .. i end
        Advanced:AddDropdown("UI_Big", { Title = "Big Dropdown", Values = list, Default = 1 })
    end,
})

---------------------------------------------------------------- APPEARANCE
local Look = Tabs.Look:AddSection("Giao diện")

local function apply(fn)
    if ready then fn() Library:SaveSettings() end
end

Look:AddDropdown("UI_Theme", {
    Title = "Theme",
    Values = Library.Themes,
    Default = Library.Theme,
    Callback = function(name) Library:SetTheme(name) end,
})

Look:AddColorpicker("UI_Accent", {
    Title = "Màu nhấn",
    Default = Library.AccentColor or Color3.fromRGB(76, 194, 255),
    Callback = function(c) apply(function() Library:SetAccent(c) end) end,
})

Look:AddButton({
    Title = "Khôi phục màu theme",
    Callback = function() apply(function() Library:SetAccent(nil) end) end,
})

Look:AddToggle("UI_Transparent", {
    Title = "Nền trong suốt",
    Default = Library.Transparency,
    Callback = function(v) apply(function() Library:ToggleTransparency(v) end) end,
})

Look:AddInput("UI_Image", {
    Title = "Ảnh nền",
    Description = "ID ảnh/decal, để trống để xóa",
    Default = Library.BackgroundImage,
    Finished = true,
    Callback = function(text)
        if not Library:SetBackgroundImage(text, notify) then notify("ID không hợp lệ") end
        Library:SaveSettings()
    end,
})

Look:AddSlider("UI_ImageAlpha", {
    Title = "Độ rõ ảnh nền",
    Default = Library.ImageVisibility, Min = 0.1, Max = 0.6, Rounding = 2,
    Callback = function(v) apply(function() Library:SetImageVisibility(tonumber(v)) end) end,
})

---------------------------------------------------------------- CONFIG
local FOLDER = "FluentExample"
local AUTO = FOLDER .. "/autoload.txt"
local hasFiles = writefile and readfile and isfile and isfolder and makefolder and listfiles

local function pathOf(name) return FOLDER .. "/" .. name .. ".json" end

local function listConfigs()
    local names = {}
    if hasFiles then
        for _, file in ipairs(listfiles(FOLDER)) do
            local name = file:match("([^/\\]+)%.json$")
            if name then table.insert(names, name) end
        end
    end
    return names
end

local function saveConfig(name)
    local data = {}
    for idx, o in pairs(Options) do
        if not (idx:match("^UI_") or idx:match("^CFG_")) then
            if o.Type == "Colorpicker" then
                data[idx] = { hex = o.Value:ToHex(), alpha = o.Transparency }
            elseif o.Type == "Keybind" then
                data[idx] = { key = o.Value, mode = o.Mode }
            elseif o.Type == "Slider" then
                data[idx] = { value = tonumber(o.Value) }
            elseif o.Type == "Dropdown" and o.Multi then
                local set = {}
                for k, v in pairs(o.Value) do
                    if type(k) == "string" and v then set[k] = true end
                end
                data[idx] = { value = set }
            else
                data[idx] = { value = o.Value }
            end
        end
    end
    writefile(pathOf(name), HttpService:JSONEncode(data))
end

local function loadConfig(name)
    if not isfile(pathOf(name)) then return false end
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile(pathOf(name))) end)
    if not ok then return false end
    for idx, saved in pairs(data) do
        local o = Options[idx]
        if o then
            pcall(function()
                if o.Type == "Colorpicker" then
                    o:SetValueRGB(Color3.fromHex(saved.hex), saved.alpha)
                elseif o.Type == "Keybind" then
                    o:SetValue(saved.key, saved.mode)
                else
                    o:SetValue(saved.value)
                end
            end)
        end
    end
    return true
end

local Config = Tabs.Config:AddSection("Cấu hình")

if not hasFiles then
    Config:AddParagraph({ Title = "Không hỗ trợ", Content = "Executor này không có hàm đọc/ghi file." })
else
    if not isfolder(FOLDER) then makefolder(FOLDER) end

    Config:AddInput("CFG_Name", { Title = "Tên config", Default = "default" })
    local List = Config:AddDropdown("CFG_List", { Title = "Danh sách", Values = listConfigs(), AllowNull = true })

    local function refresh()
        List:SetValues(listConfigs())
        List:SetValue(nil)
    end
    local function chosen()
        return List.Value or Options.CFG_Name.Value:gsub("[^%w_%- ]", "")
    end

    Config:AddButton({ Title = "Lưu", Callback = function()
        local name = Options.CFG_Name.Value:gsub("[^%w_%- ]", "")
        if name == "" then return notify("Tên config không hợp lệ") end
        saveConfig(name)
        refresh()
        notify("Đã lưu: " .. name)
    end })
    Config:AddButton({ Title = "Tải", Callback = function()
        local name = chosen()
        notify(loadConfig(name) and ("Đã tải: " .. name) or ("Không tải được: " .. name))
    end })
    Config:AddButton({ Title = "Tự tải khi chạy", Callback = function()
        local name = chosen()
        if not isfile(pathOf(name)) then return notify("Hãy lưu config trước") end
        writefile(AUTO, name)
        notify("Autoload: " .. name)
    end })
    Config:AddButton({ Title = "Làm mới danh sách", Callback = refresh })
end

Config:AddButton({ Title = "Unload UI", Callback = function() Library:Destroy() end })

Window:SelectTab(1)
ready = true
if hasFiles and isfile(AUTO) then loadConfig(readfile(AUTO)) end
notify("Đã tải xong")
