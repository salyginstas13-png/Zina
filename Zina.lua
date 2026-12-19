if not game:IsLoaded() then game.Loaded:Wait() end
local P=game:GetService("Players")
local RS=game:GetService("RunService")
local L=game:GetService("Lighting")
local TS=game:GetService("TeleportService")
local W=game:GetService("Workspace")
local CG=game:GetService("CoreGui")
local HS=game:GetService("HttpService")
local St=game:GetService("Stats")
local MS=game:GetService("MarketplaceService")
local UIS=game:GetService("UserInputService")
local SG=game:GetService("StarterGui")
local RepS=game:GetService("ReplicatedStorage")
local TwS=game:GetService("TweenService")
local LP=P.LocalPlayer
while not LP do task.wait() LP=P.LocalPlayer end

local function NotifySys(txt)
    pcall(function() SG:SetCore("SendNotification",{Title="Unverse",Text=tostring(txt),Duration=6}) end)
end

local function GuiRoot()
    local ok,h=pcall(function() return gethui and gethui() end)
    if ok and h then return h end
    if pcall(function() return CG.Name end) then return CG end
    return LP:WaitForChild("PlayerGui")
end

local function CreateLoader()
    for _,r in ipairs({GuiRoot(),CG,LP:FindFirstChild("PlayerGui")}) do
        if r then
            pcall(function()
                local old=r:FindFirstChild("Unverse_Loader")
                if old then old:Destroy() end
            end)
        end
    end
    local oldBlur=L:FindFirstChild("Unverse_LoadBlur")
    if oldBlur then pcall(function() oldBlur:Destroy() end) end

    local blur=Instance.new("BlurEffect")
    blur.Name="Unverse_LoadBlur"
    blur.Size=0
    blur.Parent=L

    local gui=Instance.new("ScreenGui")
    gui.Name="Unverse_Loader"
    gui.IgnoreGuiInset=true
    gui.ResetOnSpawn=false
    gui.DisplayOrder=99999
    gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    gui.Parent=GuiRoot()

    local bg=Instance.new("Frame",gui)
    bg.Name="Backdrop"
    bg.Size=UDim2.fromScale(1,1)
    bg.BackgroundColor3=Color3.fromRGB(8,7,9)
    bg.BackgroundTransparency=1
    bg.BorderSizePixel=0
    bg.ZIndex=1

    local box=Instance.new("Frame",gui)
    box.Name="Center"
    box.AnchorPoint=Vector2.new(0.5,0.5)
    box.Position=UDim2.fromScale(0.5,0.515)
    box.Size=UDim2.fromOffset(250,74)
    box.BackgroundTransparency=1
    box.ZIndex=2

    local title=Instance.new("TextLabel",box)
    title.Name="Title"
    title.Size=UDim2.new(1,0,0,36)
    title.Position=UDim2.fromOffset(0,0)
    title.BackgroundTransparency=1
    title.Font=Enum.Font.GothamBlack
    title.Text="UNVERSE"
    title.TextSize=32
    title.TextColor3=Color3.fromRGB(245,245,245)
    title.TextTransparency=1
    title.TextStrokeColor3=Color3.new(0,0,0)
    title.TextStrokeTransparency=1
    title.TextXAlignment=Enum.TextXAlignment.Center
    title.ZIndex=3

    local track=Instance.new("Frame",box)
    track.Name="Track"
    track.Size=UDim2.new(1,0,0,2)
    track.Position=UDim2.fromOffset(0,45)
    track.BackgroundColor3=Color3.fromRGB(255,255,255)
    track.BackgroundTransparency=1
    track.BorderSizePixel=0
    track.ClipsDescendants=true
    track.ZIndex=3
    Instance.new("UICorner",track).CornerRadius=UDim.new(1,0)

    local fill=Instance.new("Frame",track)
    fill.Name="Fill"
    fill.Size=UDim2.fromScale(0,1)
    fill.BackgroundColor3=Color3.fromRGB(255,255,255)
    fill.BackgroundTransparency=1
    fill.BorderSizePixel=0
    fill.ZIndex=4
    Instance.new("UICorner",fill).CornerRadius=UDim.new(1,0)

    local statusLbl=Instance.new("TextLabel",box)
    statusLbl.Name="Status"
    statusLbl.Size=UDim2.new(0.76,0,0,16)
    statusLbl.Position=UDim2.fromOffset(0,53)
    statusLbl.BackgroundTransparency=1
    statusLbl.Font=Enum.Font.Gotham
    statusLbl.Text="Initializing"
    statusLbl.TextSize=11
    statusLbl.TextColor3=Color3.fromRGB(195,195,200)
    statusLbl.TextTransparency=1
    statusLbl.TextXAlignment=Enum.TextXAlignment.Left
    statusLbl.ZIndex=3

    local pctLbl=Instance.new("TextLabel",box)
    pctLbl.Name="Percent"
    pctLbl.Size=UDim2.new(0.24,0,0,16)
    pctLbl.Position=UDim2.new(0.76,0,0,53)
    pctLbl.BackgroundTransparency=1
    pctLbl.Font=Enum.Font.Gotham
    pctLbl.Text="0%"
    pctLbl.TextSize=11
    pctLbl.TextColor3=Color3.fromRGB(195,195,200)
    pctLbl.TextTransparency=1
    pctLbl.TextXAlignment=Enum.TextXAlignment.Right
    pctLbl.ZIndex=3

    local fadeIn=TweenInfo.new(0.32,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
    pcall(function()
        TwS:Create(blur,fadeIn,{Size=24}):Play()
        TwS:Create(bg,fadeIn,{BackgroundTransparency=0.28}):Play()
        TwS:Create(box,fadeIn,{Position=UDim2.fromScale(0.5,0.5)}):Play()
        TwS:Create(title,fadeIn,{TextTransparency=0,TextStrokeTransparency=0.82}):Play()
        TwS:Create(track,fadeIn,{BackgroundTransparency=0.85}):Play()
        TwS:Create(fill,fadeIn,{BackgroundTransparency=0}):Play()
        TwS:Create(statusLbl,fadeIn,{TextTransparency=0.18}):Play()
        TwS:Create(pctLbl,fadeIn,{TextTransparency=0.18}):Play()
    end)

    local alive=true
    local finished=false
    local displayPct=0
    local targetPct=12
    local creepMax=26
    local baseStatus="Initializing"
    local conn

    local function StatusByPct(p)
        if p<55 then return "Loading interface"
        elseif p<75 then return "Loading modules"
        elseif p<90 then return "Loading visuals"
        elseif p<99 then return "Applying settings"
        else return "Ready" end
    end

    conn=RS.RenderStepped:Connect(function(dt)
        if not alive or finished then return end
        if not gui or not gui.Parent then alive=false return end
        dt=math.clamp(dt,0,0.05)
        if displayPct<targetPct then
            local step=math.max((targetPct-displayPct)*dt*5.5,dt*18)
            displayPct=math.min(targetPct,displayPct+step)
        elseif displayPct<creepMax then
            local remain=creepMax-displayPct
            displayPct=math.min(creepMax,displayPct+math.max(remain*dt*0.85,dt*2.8))
        end
        fill.Size=UDim2.fromScale(displayPct/100,1)
        pctLbl.Text=tostring(math.floor(displayPct+0.5)).."%"
        local dots=math.floor(tick()*2.6)%4
        statusLbl.Text=baseStatus..string.rep(".",dots)
    end)

    local function Cleanup()
        if conn then pcall(function() conn:Disconnect() end) conn=nil end
        if gui then pcall(function() gui:Destroy() end) end
        if blur then pcall(function() blur:Destroy() end) end
    end

    return {
        Set=function(pct,txt,maxCreep)
            if not alive or finished then return end
            if type(pct)=="number" then
                targetPct=math.max(targetPct,math.clamp(pct,0,100))
            end
            if type(maxCreep)=="number" then
                creepMax=math.max(creepMax,math.clamp(maxCreep,targetPct,99))
            elseif type(pct)=="number" then
                creepMax=math.max(creepMax,math.min(99,targetPct))
            end
            if type(txt)=="string" then
                baseStatus=txt
            end
        end,
        Destroy=function()
            alive=false
            finished=true
            Cleanup()
        end,
        Finish=function()
            if not alive or finished then return end
            finished=true
            targetPct=100
            creepMax=100
            if conn then pcall(function() conn:Disconnect() end) conn=nil end
            local startPct=displayPct
            local dur=math.clamp((100-startPct)/95,0.35,0.85)
            local t0=tick()
            while alive and gui and gui.Parent and (tick()-t0)<dur do
                local alpha=math.clamp((tick()-t0)/dur,0,1)
                local eased=1-(1-alpha)^3
                local cur=startPct+(100-startPct)*eased
                fill.Size=UDim2.fromScale(cur/100,1)
                pctLbl.Text=tostring(math.floor(cur+0.5)).."%"
                if cur>=99 then
                    statusLbl.Text="Ready"
                else
                    local dots=math.floor(tick()*2.6)%4
                    statusLbl.Text=StatusByPct(cur)..string.rep(".",dots)
                end
                RS.RenderStepped:Wait()
            end
            if not alive or not gui or not gui.Parent then Cleanup() return end
            fill.Size=UDim2.fromScale(1,1)
            pctLbl.Text="100%"
            statusLbl.Text="Ready"
            task.wait(0.2)
            alive=false
            local fadeOut=TweenInfo.new(0.38,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
            pcall(function()
                TwS:Create(blur,fadeOut,{Size=0}):Play()
                TwS:Create(bg,fadeOut,{BackgroundTransparency=1}):Play()
                TwS:Create(box,fadeOut,{Position=UDim2.fromScale(0.5,0.485)}):Play()
                TwS:Create(title,fadeOut,{TextTransparency=1,TextStrokeTransparency=1}):Play()
                TwS:Create(track,fadeOut,{BackgroundTransparency=1}):Play()
                TwS:Create(fill,fadeOut,{BackgroundTransparency=1}):Play()
                TwS:Create(statusLbl,fadeOut,{TextTransparency=1}):Play()
                TwS:Create(pctLbl,fadeOut,{TextTransparency=1}):Play()
            end)
            task.wait(0.42)
            Cleanup()
        end
    }
end

local Loader=CreateLoader()
task.wait(0.18)
Loader.Set(24,"Loading interface",56)

local WindUI=nil
for _,u in ipairs({
    "https://raw.githubusercontent.com/Footagesus/WindUI/main/main.lua",
    "https://cdn.jsdelivr.net/gh/Footagesus/WindUI@main/main.lua",
    "https://raw.githubusercontent.com/Footagesus/WindUI/refs/heads/main/main.lua",
    "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"
}) do
    local okGet,body=pcall(function() return game:HttpGet(u) end)
    if okGet and type(body)=="string" and #body>5000 and not body:find("404: Not Found") then
        local fn=loadstring(body)
        if fn then
            local okRun,lib=pcall(fn)
            if okRun and type(lib)=="table" then WindUI=lib break end
        end
    end
end
if not WindUI then
    Loader.Destroy()
    NotifySys("Failed to load WindUI. Check connection / VPN.")
    return
end

Loader.Set(62,"Loading modules",74)

xpcall(function()
local FILL_TRANSPARENCY=0.82
local FILL_COLOR=Color3.fromRGB(255,255,255)
local ESP_COLOR=Color3.fromRGB(255,255,255)
local RoleColors={
    Murderer=Color3.fromRGB(255,55,55),
    Sheriff=Color3.fromRGB(55,135,255),
    Hero=Color3.fromRGB(255,220,50),
    Innocent=Color3.fromRGB(60,240,100)
}
local GUN_ESP_COLOR=RoleColors.Hero
local ESP_THICKNESS=1

local ESP_CHAR_HEIGHT=5.85
local ESP_BOX_RATIO=0.58
local ESP_CENTER_OFFSET=Vector3.new(0,-0.175,0)
local ESP_MIN_H_RATIO=0.077
local ESP_MIN_H_ABS=30
local ESP_MAX_H_ABS=42
local ESP_MIN_W_RATIO=0.60
local ESP_MAX_H_SCREEN=1.45
local ESP_MIN_CORNER_PX=5

local BaseDestroyHeight=W.FallenPartsDestroyHeight
if BaseDestroyHeight~=BaseDestroyHeight then BaseDestroyHeight=-500 end

local S={
    WalkSpeed=16,
    JumpPower=50,
    FlySpeed=50,
    Fly=false,
    Noclip=false,
    AirJump=false,
    AutoJump=false,
    KillAllType="Remote Events",
    KillAura=false,
    KillAuraRadius=15,
    ShowKillAuraRadius=false,
    TouchFling=false,
    KlickFling=false,
    AntiFling=false,
    Invisible=false,
    KillAllBtn=false,
    PinKillAllBtn=false,
    AutoFarmBtn=false,
    PinAutoFarmBtn=false,
    GrabGunBtn=false,
    PinGrabGunBtn=false,
    AutoFarm=false,
    AutoFarmMode="On Back",
    AutoFarmStyle="Ordinary",
    AutoFarmSpeed=23.7,
    AutoKillAll=false,
    AutoTpOnLobby=false,
    Skybox=false,
    SkyStyle="Cloudy Horizon",
    EspBox=false,
    EspFillBox=false,
    ColoredEsp=false,
    EspName=false,
    EspDistance=false,
    EspHealthBar=false,
    EspTracers=false,
    EspGun=false,
    EspFillGun=false,
    EspDistanceGun=false,
    EspNameGun=false,
    EspLineGun=false,
    EspMaxDistance=1000,
    ShowMessages=false,
    ShowComments=false,
    Language="English",
    MenuColor=Color3.fromHex("#050505")
}

local LangText={
    ["English"]={
        Main="Main",Combat="Combat",Visuals="Visuals",Player="Player",Fling="Fling",Misc="Misc",Buttons="Buttons",AutoFarm="Auto Farm",Settings="Settings",
        InfoScript="Script Information",InfoPlayer="Player Information",InfoPlace="Place Information",InfoPerf="My FPS & Ping",
        KillAll="Kill All",KillAllType="Kill All Type",KillAura="Kill Aura",KillAuraRadius="Kill Aura Radius",ShowKillAuraRadius="Show Kill Aura Radius",
        FlingMurder="Fling Murder",FlingSheriff="Fling Sheriff",FlingAll="Fling All",FlingSelected="Fling",FlingList="Fling List",TouchFling="Touch Fling",KlickFling="Klick Fling",
        GrabGun="Grab Gun",AntiFling="Anti Fling",Invisible="Invisible",
        KillAllBtn="Kill All Button",PinKillAllBtn="Pin Kill All Button",
        AutoFarmBtn="Auto Farm Button",PinAutoFarmBtn="Pin Auto Farm Button",
        GrabGunBtn="Grab Gun Button",PinGrabGunBtn="Pin Grab Gun Button",
        AutoFarmToggle="Auto Farm",AutoFarmMode="Auto Farm Mode",AutoFarmStyle="Auto Farm Style",AutoFarmSpeed="Auto Farm Speed",
        AutoKillAll="Auto Kill All",AutoTpOnLobby="Auto Tp On Lobby",
        WalkSpeed="WalkSpeed",JumpPower="Jump Power",FlySpeed="Fly Speed",
        Fly="Fly",Noclip="Noclip",AirJump="Air Jump",AutoJump="Auto Jump",
        Skybox="Custom Skybox",SkyStyle="Skybox Style",
        EspBox="Corner ESP",
        EspFillBox="Fill Box",ColoredEsp="Colored Esp",
        EspName="Player Name",EspDistance="Distance",EspHealthBar="Health Bar",
        EspTracers="Tracers",EspMaxDistance="Max Distance",
        EspGun="Esp Gun",EspFillGun="Fill Gun Esp",EspDistanceGun="Distance Gun Esp",EspNameGun="Name Gun Esp",EspLineGun="Line Gun Esp",
        ShowMessages="Show Messages",ShowComments="Show Comments On Functions",
        Language="Language",MenuColor="Menu Color",
        CfgName="Config Name",CfgPlaceholder="Enter name...",CfgSelect="Select Config",
        CfgSave="Save Config",CfgLoad="Load Config",CfgDelete="Delete Config",
        Unload="Unload Script",Leave="Leave",Rejoin="Rejoin",Respawn="Respawn",
        N_Saved="Config saved: ",N_NotFound="Config not found",N_Loaded="Config loaded: ",
        N_Deleted="Config deleted: ",N_LoadedHub="Unverse loaded!",N_NoKnife="Knife not found",
        N_NoGun="Gun not found",N_HaveGun="You already have the gun",N_MurdererGun="Murderer cannot grab the gun",
        N_NoMurder="Murderer not found",N_NoSheriff="Sheriff not found",N_NoTarget="Select player(s) to fling",
        N_NoLobby="Lobby not found",N_FlingSheriff="Flinging sheriff..."
    },
    ["Русский"]={
        Main="Главная",Combat="Бой",Visuals="Визуалы",Player="Игрок",Fling="Fling",Misc="Misc",Buttons="Buttons",AutoFarm="Авто-фарм",Settings="Настройки",
        InfoScript="Информация о скрипте",InfoPlayer="Информация обо мне",InfoPlace="Информация о плейсе",InfoPerf="Мой FPS и Пинг",
        KillAll="Kill All",KillAllType="Kill All Type",KillAura="Kill Aura",KillAuraRadius="Kill Aura Radius",ShowKillAuraRadius="Show Kill Aura Radius",
        FlingMurder="Fling Murder",FlingSheriff="Fling Sheriff",FlingAll="Fling All",FlingSelected="Fling",FlingList="Fling List",TouchFling="Touch Fling",KlickFling="Klick Fling",
        GrabGun="Grab Gun",AntiFling="Anti Fling",Invisible="Invisible",
        KillAllBtn="Kill All Button",PinKillAllBtn="Pin Kill All Button",
        AutoFarmBtn="Auto Farm Button",PinAutoFarmBtn="Pin Auto Farm Button",
        GrabGunBtn="Grab Gun Button",PinGrabGunBtn="Pin Grab Gun Button",
        AutoFarmToggle="Auto Farm",AutoFarmMode="Auto Farm Mode",AutoFarmStyle="Auto Farm Style",AutoFarmSpeed="Auto Farm Speed",
        AutoKillAll="Auto Kill All",AutoTpOnLobby="Auto Tp On Lobby",
        WalkSpeed="Скорость (WalkSpeed)",JumpPower="Сила прыжка (Jump Power)",FlySpeed="Скорость полёта (Fly Speed)",
        Fly="Полёт (Fly)",Noclip="Сквозь стены (Noclip)",AirJump="Прыжок в воздухе (Air Jump)",AutoJump="Автопрыжок (Auto Jump)",
        Skybox="Кастомное небо",SkyStyle="Стиль неба",
        EspBox="Corner ESP",
        EspFillBox="Заливка бокса (Fill Box)",ColoredEsp="Colored Esp (цвет роли)",
        EspName="Ник игрока",EspDistance="Дистанция",EspHealthBar="Полоска здоровья",
        EspTracers="Линии (Tracers)",EspMaxDistance="Макс. дистанция",
        EspGun="Esp Gun",EspFillGun="Fill Gun Esp",EspDistanceGun="Distance Gun Esp",EspNameGun="Name Gun Esp",EspLineGun="Line Gun Esp",
        ShowMessages="Показывать уведомления",ShowComments="Показывать описания функций",
        Language="Язык",MenuColor="Цвет меню",
        CfgName="Имя конфига",CfgPlaceholder="Введите имя...",CfgSelect="Выбор конфига",
        CfgSave="Сохранить конфиг",CfgLoad="Загрузить конфиг",CfgDelete="Удалить конфиг",
        Unload="Выгрузить скрипт",Leave="Выйти с сервера",Rejoin="Перезайти",Respawn="Возродиться",
        N_Saved="Конфиг сохранен: ",N_NotFound="Конфиг не найден",N_Loaded="Конфиг загружен: ",
        N_Deleted="Конфиг удален: ",N_LoadedHub="Unverse успешно загружен!",N_NoKnife="Нож не найден",
        N_NoGun="Пистолет не найден",N_HaveGun="Пистолет уже у тебя",N_MurdererGun="Убийца не может подобрать пистолет",
        N_NoMurder="Убийца не найден",N_NoSheriff="Шериф не найден",N_NoTarget="Выбери игрока(ов) для флинга",
        N_NoLobby="Лобби не найдено",N_FlingSheriff="Флинг шерифа..."
    },
    ["العربية"]={
        Main="الرئيسية",Combat="القتال",Visuals="المرئيات",Player="اللاعب",Fling="Fling",Misc="متنوعات",Buttons="الأزرار",AutoFarm="التجميع التلقائي",Settings="الإعدادات",
        InfoScript="معلومات السكربت",InfoPlayer="معلوماتي",InfoPlace="معلومات الماب",InfoPerf="الفريمات والبنق",
        KillAll="Kill All",KillAllType="Kill All Type",KillAura="Kill Aura",KillAuraRadius="Kill Aura Radius",ShowKillAuraRadius="Show Kill Aura Radius",
        FlingMurder="Fling Murder",FlingSheriff="Fling Sheriff",FlingAll="Fling All",FlingSelected="Fling",FlingList="Fling List",TouchFling="Touch Fling",KlickFling="Klick Fling",
        GrabGun="Grab Gun",AntiFling="Anti Fling",Invisible="Invisible",
        KillAllBtn="Kill All Button",PinKillAllBtn="Pin Kill All Button",
        AutoFarmBtn="Auto Farm Button",PinAutoFarmBtn="Pin Auto Farm Button",
        GrabGunBtn="Grab Gun Button",PinGrabGunBtn="Pin Grab Gun Button",
        AutoFarmToggle="Auto Farm",AutoFarmMode="Auto Farm Mode",AutoFarmStyle="Auto Farm Style",AutoFarmSpeed="Auto Farm Speed",
        AutoKillAll="Auto Kill All",AutoTpOnLobby="Auto Tp On Lobby",
        WalkSpeed="سرعة المشي",JumpPower="قوة القفز",FlySpeed="سرعة الطيران",
        Fly="طيران",Noclip="اختراق الجدران (Noclip)",AirJump="قفز في الهواء",AutoJump="قفز تلقائي",
        Skybox="سماء مخصصة",SkyStyle="نمط السماء",
        EspBox="Corner ESP",
        EspFillBox="تعبئة المربع",ColoredEsp="لون التعبئة حسب الدور",
        EspName="اسم اللاعب",EspDistance="المسافة",EspHealthBar="شريط الصحة",
        EspTracers="خطوط التتبع",EspMaxDistance="أقصى مسافة",
        EspGun="Esp Gun",EspFillGun="Fill Gun Esp",EspDistanceGun="Distance Gun Esp",EspNameGun="Name Gun Esp",EspLineGun="Line Gun Esp",
        ShowMessages="إظهار الإشعارات",ShowComments="إظهار وصف الميزات",
        Language="اللغة",MenuColor="لون القائمة",
        CfgName="اسم الإعداد",CfgPlaceholder="أدخل الاسم...",CfgSelect="اختر الإعداد",
        CfgSave="حفظ الإعداد",CfgLoad="تحميل الإعداد",CfgDelete="حذف الإعداد",
        Unload="إيقاف السكربت",Leave="مغادرة السيرفر",Rejoin="إعادة الانضمام",Respawn="إعادة الظهور",
        N_Saved="تم حفظ الإعداد: ",N_NotFound="الإعداد غير موجود",N_Loaded="تم تحميل الإعداد: ",
        N_Deleted="تم حذف الإعداد: ",N_LoadedHub="تم تحميل Unverse بنجاح!",N_NoKnife="السكين غير موجود",
        N_NoGun="المسدس غير موجود",N_HaveGun="المسدس معك بالفعل",N_MurdererGun="القاتل لا يمكنه أخذ المسدس",
        N_NoMurder="لم يتم العثور على القاتل",N_NoSheriff="لم يتم العثور على الشريف",N_NoTarget="اختر لاعباً واحداً على الأقل",
        N_NoLobby="لم يتم العثور على اللوبي",N_FlingSheriff="جاري رمي الشريف..."
    }
}

local DescText={
    ["English"]={
        KillAll="Eliminate alive players using the selected Kill All Type",
        KillAllType="Remote Events (no TP), Teleport (TP to targets), or Bring (pull targets)",
        KillAura="Automatically attack players inside Kill Aura Radius",
        KillAuraRadius="Kill Aura attack and ring radius (5-60 studs)",
        ShowKillAuraRadius="Draw a smooth circular ring around your character",
        FlingMurder="Fling the current murderer (Shitaro style)",
        FlingSheriff="Fling the current sheriff or hero (Shitaro style)",
        FlingAll="Fling every other player on the server",
        FlingSelected="Fling players chosen in Fling List",
        FlingList="Select one or more players to fling",
        TouchFling="Hidden velocity fling on touch (Shitaro style)",
        KlickFling="Click or tap any player to fling them",
        GrabGun="If sheriff is alive in round, flings them into void, grabs gun and returns",
        AntiFling="Blocks collisions and flings from other players (Shitaro / Infinite Yield style)",
        Invisible="Translucent local walk while server hitbox darts under the map without void death",
        KillAllBtn="Overlay round dark Kill All button (hidden while menu is open)",
        PinKillAllBtn="Lock Kill All button position",
        AutoFarmBtn="Overlay round dark Farm button to toggle Auto Farm",
        PinAutoFarmBtn="Lock Auto Farm button position",
        GrabGunBtn="Overlay button that flings alive sheriff, grabs gun and returns",
        PinGrabGunBtn="Lock Grab Gun button position",
        AutoFarmToggle="Smooth noclip flight straight to nearest coin",
        AutoFarmMode="Choose On Back or Standing posture while farming",
        AutoFarmStyle="Ordinary (normal flight) or Hidden (stays under the map)",
        AutoFarmSpeed="Auto Farm flight speed (12-24)",
        AutoKillAll="Automatically Kill All via remotes without TP when bag is full",
        AutoTpOnLobby="Automatically teleport to lobby when bag is full",
        WalkSpeed="Adjust character movement speed (10-100)",
        JumpPower="Adjust character jump power (40-200)",
        FlySpeed="Adjust flight speed (15-150)",
        Fly="Infinite Yield style flight",
        Noclip="Walk through walls and solid objects",
        AirJump="Jump infinitely in mid-air",
        AutoJump="Automatically jump continuously on ground",
        Skybox="Enable custom skybox",
        EspBox="Show 2D corner box around players (enables Fill, Name, Distance, Health Bar)",
        EspFillBox="Fill inside the ESP box (requires Corner ESP)",
        ColoredEsp="Color Fill Box by player MM2 role (Red/Blue/Yellow/Green)",
        EspName="Display player name and hide default Roblox names (requires Corner ESP)",
        EspDistance="Display distance in meters below the box (requires Corner ESP)",
        EspHealthBar="Display health bar on the left side (requires Corner ESP)",
        EspTracers="Draw lines from bottom of screen to players",
        EspMaxDistance="Maximum render distance for player ESP",
        EspGun="Show 2D corner box around dropped gun (Hero color)",
        EspFillGun="Fill inside the dropped gun ESP box (Hero color)",
        EspDistanceGun="Show distance in meters below dropped gun",
        EspNameGun="Show Gun label above dropped gun (Hero color)",
        EspLineGun="Draw line from bottom of screen to dropped gun (Hero color)",
        ShowMessages="Show hub notifications",
        ShowComments="Show descriptions under functions",
        CfgName="New config name",
        CfgSave="Save current settings",
        CfgLoad="Load selected config",
        CfgDelete="Delete selected config",
        Unload="Unload script and restore defaults",
        Leave="Disconnect from server",
        Rejoin="Reconnect to current server",
        Respawn="Respawn your character"
    },
    ["Русский"]={
        KillAll="Убивает живых игроков выбранным типом Kill All Type",
        KillAllType="Remote Events (без ТП), Teleport (ТП к игрокам) или Bring (притянуть к себе)",
        KillAura="Автоматически атакует игроков в радиусе Kill Aura",
        KillAuraRadius="Радиус атаки и круга Kill Aura (5-60 стадов)",
        ShowKillAuraRadius="Рисует ровный круглый контур вокруг персонажа",
        FlingMurder="Флинг убийцы (стиль Shitaro)",
        FlingSheriff="Флинг шерифа или героя (стиль Shitaro)",
        FlingAll="Флинг всех игроков на сервере",
        FlingSelected="Флинг игроков, выбранных в Fling List",
        FlingList="Выбор одного или нескольких игроков для флинга",
        TouchFling="Скрытый импульс флинга при касании (стиль Shitaro)",
        KlickFling="Флинг игрока по клику или тапу по нему",
        GrabGun="В раунде при живом шерифе флингит его в войд, забирает пистолет и возвращает обратно",
        AntiFling="Защита от флинга и коллизий игроков (как в Shitaro / Infinite Yield)",
        Invisible="Полупрозрачный персонаж ходит на месте, хитбокс быстро движется под картой без смерти",
        KillAllBtn="Оверлейная круглая чёрно-прозрачная кнопка Kill All (скрыта при открытом меню)",
        PinKillAllBtn="Закрепить позицию кнопки Kill All",
        AutoFarmBtn="Оверлейная круглая кнопка Farm (включает/выключает авто-фарм)",
        PinAutoFarmBtn="Закрепить позицию кнопки Farm",
        GrabGunBtn="Оверлейная кнопка: флингит живого шерифа, забирает пистолет и возвращает обратно",
        PinGrabGunBtn="Закрепить позицию кнопки Grab Gun",
        AutoFarmToggle="Плавный ноуклип-полёт к ближайшей монете без колыхания",
        AutoFarmMode="Положение персонажа при фарме: On Back или Standing",
        AutoFarmStyle="Ordinary (обычный) или Hidden (всегда под картой)",
        AutoFarmSpeed="Скорость полёта авто-фарма (12-24)",
        AutoKillAll="После заполнения мешка автоматически убивает всех ремоутами без ТП",
        AutoTpOnLobby="После заполнения мешка автоматически телепортирует в лобби",
        WalkSpeed="Регулировка скорости передвижения (10-100)",
        JumpPower="Регулировка силы прыжка (40-200)",
        FlySpeed="Регулировка скорости полёта (15-150)",
        Fly="Полёт как в Infinite Yield (камера + джойстик/WASD)",
        Noclip="Позволяет проходить сквозь стены и объекты",
        AirJump="Позволяет прыгать в воздухе неограниченное число раз",
        AutoJump="Автоматически прыгает при касании земли",
        Skybox="Включить кастомное небо",
        EspBox="Угловая 2D рамка вокруг игроков (включает показ Fill, Name, Distance, Health Bar)",
        EspFillBox="Заливать внутреннюю область бокса (работает при Corner ESP)",
        ColoredEsp="Окрашивает Fill Box в цвет роли игрока в MM2",
        EspName="Показывать ник и скрывать стандартные ники Roblox (работает при Corner ESP)",
        EspDistance="Показывать дистанцию под боксом (работает при Corner ESP)",
        EspHealthBar="Показывать полоску здоровья слева (работает при Corner ESP)",
        EspTracers="Линии от низа экрана к игрокам",
        EspMaxDistance="Максимальная дистанция отображения ESP игроков",
        EspGun="Угловая 2D рамка вокруг выпавшего пистолета (цвет героя)",
        EspFillGun="Заливка бокса выпавшего пистолета (цвет героя)",
        EspDistanceGun="Показывать дистанцию до выпавшего пистолета",
        EspNameGun="Показывать название Gun над выпавшим пистолетом (цвет героя)",
        EspLineGun="Линия от низа экрана к выпавшему пистолету (цвет героя)",
        ShowMessages="Показывать уведомления хаба",
        ShowComments="Показывать описания под функциями",
        CfgName="Имя нового конфига",
        CfgSave="Сохранить текущие настройки",
        CfgLoad="Загрузить выбранный конфиг",
        CfgDelete="Удалить выбранный конфиг",
        Unload="Полностью выгрузить скрипт",
        Leave="Выйти с сервера",
        Rejoin="Перезайти на сервер",
        Respawn="Возродиться"
    },
    ["العربية"]={
        KillAll="القضاء على اللاعبين باستخدام النمط المحدد في Kill All Type",
        KillAllType="Remote Events (بدون انتقال)، Teleport أو Bring",
        KillAura="مهاجمة اللاعبين تلقائياً داخل نطاق Kill Aura",
        KillAuraRadius="نصف قطر هجوم وحلقة Kill Aura (5-60)",
        ShowKillAuraRadius="رسم دائرة سلسة حول شخصيتك",
        FlingMurder="رمي القاتل (أسلوب Shitaro)",
        FlingSheriff="رمي الشريف أو البطل (أسلوب Shitaro)",
        FlingAll="رمي جميع اللاعبين في السيرفر",
        FlingSelected="رمي اللاعبين المحددين في Fling List",
        FlingList="اختر لاعباً أو أكثر للرمي",
        TouchFling="رمي مخفي عند اللمس (أسلوب Shitaro)",
        KlickFling="اضغط على أي لاعب لرميه",
        GrabGun="إذا كان الشريف حياً في الجولة يتم رميه ثم أخذ المسدس والعودة فوراً",
        AntiFling="حماية من الرمي والتصادم (أسلوب Shitaro / Infinite Yield)",
        Invisible="شخصية نصف شفافة تتحرك في مكانها بينما الهيت بوكس يتحرك بسرعة تحت الخريطة",
        KillAllBtn="زر Kill All دائري أسود شفاف (يختفي أثناء فتح القائمة)",
        PinKillAllBtn="تثبيت موقع زر Kill All",
        AutoFarmBtn="زر Farm دائري أسود شفاف لتشغيل أو إيقاف التجميع",
        PinAutoFarmBtn="تثبيت موقع زر Farm",
        GrabGunBtn="زر يرمي الشريف الحي ويأخذ المسدس ثم يعيدك فوراً",
        PinGrabGunBtn="تثبيت موقع زر Grab Gun",
        AutoFarmToggle="طيران سلس باختراق الجدران نحو أقرب عملة",
        AutoFarmMode="وضعية الشخصية أثناء التجميع: On Back أو Standing",
        AutoFarmStyle="Ordinary (عادي) أو Hidden (تحت الخريطة دائماً)",
        AutoFarmSpeed="سرعة الطيران أثناء التجميع (12-24)",
        AutoKillAll="قتل الجميع عبر الريموت بدون انتقال بعد امتلاء الحقيبة",
        AutoTpOnLobby="الانتقال التلقائي إلى اللوبي بعد امتلاء الحقيبة",
        WalkSpeed="تعديل سرعة حركة اللاعب (10-100)",
        JumpPower="تعديل قوة قفز اللاعب (40-200)",
        FlySpeed="تعديل سرعة الطيران (15-150)",
        Fly="طيران حر مثل Infinite Yield",
        Noclip="يتيح المرور عبر الجدران والعوائق",
        AirJump="القفز في الهواء بلا حدود",
        AutoJump="القفز التلقائي المستمر",
        Skybox="تفعيل السماء المخصصة",
        EspBox="مربع زوايا 2D حول اللاعبين (يفعّل عرض Fill و Name و Distance و Health Bar)",
        EspFillBox="تعبئة داخل مربع الكشف (يتطلب Corner ESP)",
        ColoredEsp="تلوين تعبئة المربع حسب دور اللاعب في MM2",
        EspName="إظهار اسم اللاعب وإخفاء أسماء روبلوكس (يتطلب Corner ESP)",
        EspDistance="إظهار المسافة أسفل المربع (يتطلب Corner ESP)",
        EspHealthBar="إظهار شريط الصحة على اليسار (يتطلب Corner ESP)",
        EspTracers="رسم خطوط من أسفل الشاشة إلى اللاعبين",
        EspMaxDistance="أقصى مسافة لعرض كشف اللاعبين",
        EspGun="مربع زوايا 2D حول المسدس الساقط (لون البطل)",
        EspFillGun="تعبئة مربع المسدس الساقط (لون البطل)",
        EspDistanceGun="إظهار المسافة إلى المسدس الساقط",
        EspNameGun="إظهار اسم Gun فوق المسدس الساقط (لون البطل)",
        EspLineGun="خط من أسفل الشاشة إلى المسدس الساقط (لون البطل)",
        ShowMessages="إظهار إشعارات القائمة",
        ShowComments="إظهار الشرح أسفل كل ميزة",
        CfgName="اسم ملف الإعدادات الجديد",
        CfgSave="حفظ الإعدادات الحالية",
        CfgLoad="تحميل الإعدادات المختارة",
        CfgDelete="حذف الإعدادات المختارة",
        Unload="إيقاف السكربت واستعادة الافتراضي",
        Leave="مغادرة السيرفر",
        Rejoin="إعادة الانضمام إلى السيرفر",
        Respawn="إعادة إحياء الشخصية"
    }
}

local ReverseKey={}
for _,tbl in pairs(LangText) do
    for k,v in pairs(tbl) do ReverseKey[v]=k end
end

local function Tr(k)
    local t=LangText[S.Language] or LangText["English"]
    return t[k] or LangText["English"][k] or k
end

local RT={Unloaded=false,Conns={}}
local function Track(c) if c then table.insert(RT.Conns,c) end return c end
local function Notify(m,d) if not RT.Unloaded and S.ShowMessages then pcall(function() WindUI:Notify({Title="Unverse",Content=m,Duration=d or 2.5}) end) end end
local function ToHex(c) return "#"..c:ToHex() end

local function ApplyMenuColor(col)
    if typeof(col)~="Color3" then return end
    S.MenuColor=col
    local h,s,v=col:ToHSV()
    local bg,panel,outline,accent
    if v<=0.08 then
        bg=col
        panel=Color3.fromHSV(h,s,math.min(1,v+0.05))
        outline=Color3.fromHex("#1C1C1C")
        accent=Color3.new(1,1,1)
    else
        bg=Color3.fromHSV(h,math.min(1,s*0.85),math.clamp(v*0.22,0.04,0.25))
        panel=Color3.fromHSV(h,math.min(1,s*0.85),math.clamp(v*0.30,0.07,0.34))
        outline=Color3.fromHSV(h,s,math.clamp(v*0.75,0.25,0.85))
        accent=col
    end
    pcall(function()
        WindUI:AddTheme({
            Name="Unverse_Custom",
            Accent=ToHex(accent),
            Dialog=ToHex(bg),
            Outline=ToHex(outline),
            Text="#FFFFFF",
            Placeholder="#8A8A8A",
            Background=ToHex(bg),
            Button=ToHex(panel),
            Icon=ToHex(accent),
            Toggle=ToHex(col),
            Slider=ToHex(col),
            Checkbox=ToHex(col),
            PanelBackground=ToHex(panel),
            ElementBackground=ToHex(panel),
            WindowBackground=ToHex(bg),
            WindowShadow="#000000"
        })
        WindUI:SetTheme("Unverse_Custom")
    end)
end

ApplyMenuColor(S.MenuColor)

local Window=WindUI:CreateWindow({
    Title="Unverse",Icon="zap",Author="Murder Mystery 2",Size=UDim2.fromOffset(550,410),Transparent=true,Theme="Unverse_Custom",Resizable=true,SideBarWidth=165,
    OpenButton={Title="Unverse",Icon="zap",CornerRadius=UDim.new(1,0),StrokeThickness=2,Color=ColorSequence.new(Color3.fromHex("#050505"),Color3.fromHex("#050505")),OnlyMobile=false,Enabled=true,Draggable=true}
})

-- Порядок вкладок: Fling -> Misc -> Buttons
local Tabs={}
Tabs.Main=Window:Tab({Title=Tr("Main"),Icon="house"})
Tabs.Combat=Window:Tab({Title=Tr("Combat"),Icon="swords"})
Tabs.Visuals=Window:Tab({Title=Tr("Visuals"),Icon="eye"})
Tabs.Player=Window:Tab({Title=Tr("Player"),Icon="user"})
Tabs.Fling=Window:Tab({Title=Tr("Fling"),Icon="wind"})
Tabs.Misc=Window:Tab({Title=Tr("Misc"),Icon="layers"})
Tabs.Buttons=Window:Tab({Title=Tr("Buttons"),Icon="wrench"})
Tabs.AutoFarm=Window:Tab({Title=Tr("AutoFarm"),Icon="coins"})
Tabs.Settings=Window:Tab({Title=Tr("Settings"),Icon="settings"})
local UI={}

local function FormatNum(n)
    local s=tostring(math.floor(tonumber(n) or 0))
    return s:reverse():gsub("(%d%d%d)","%1 "):reverse():gsub("^ ","")
end

local InfoState={
    PlaceName="...",
    PlaceOnline="...",
    Exec=(type(identifyexecutor)=="function" and (select(1,pcall(identifyexecutor)) and identifyexecutor())) or (type(getexecutorname)=="function" and (select(1,pcall(getexecutorname)) and getexecutorname())) or "Mobile",
    Fps=60,
    Ping=0
}

task.spawn(function()
    local ok,info=pcall(function() return MS:GetProductInfo(game.PlaceId) end)
    if ok and type(info)=="table" and info.Name then
        InfoState.PlaceName=info.Name
    end
end)

task.spawn(function()
    local univId=game.GameId
    if not univId or univId==0 then
        local okU,rawU=pcall(function() return game:HttpGet("https://apis.roblox.com/universes/v1/places/"..tostring(game.PlaceId).."/universe") end)
        if okU and type(rawU)=="string" then
            local okD,decU=pcall(function() return HS:JSONDecode(rawU) end)
            if okD and type(decU)=="table" and decU.universeId then univId=decU.universeId end
        end
    end
    while not RT.Unloaded do
        if univId and univId>0 then
            local okG,rawG=pcall(function() return game:HttpGet("https://games.roblox.com/v1/games?universeIds="..tostring(univId)) end)
            if okG and type(rawG)=="string" then
                local okJ,decG=pcall(function() return HS:JSONDecode(rawG) end)
                if okJ and type(decG)=="table" and type(decG.data)=="table" and decG.data[1] and decG.data[1].playing~=nil then
                    InfoState.PlaceOnline=FormatNum(decG.data[1].playing)
                end
            end
        end
        task.wait(15)
    end
end)

local function BuildMainDescriptions()
    local lang=S.Language
    local pCount=#P:GetPlayers()
    local maxP=P.MaxPlayers
    if lang=="Русский" then
        return
            string.format("Ник: %s\nВозраст аккаунта: %d дн.\nИнжектор: %s",LP.DisplayName,LP.AccountAge,tostring(InfoState.Exec)),
            string.format("Плейс: %s\nОнлайн в плейсе: %s\nИгроков на сервере: %d / %d",InfoState.PlaceName,tostring(InfoState.PlaceOnline),pCount,maxP),
            string.format("Мой FPS: %d FPS\nМой пинг: %d ms",InfoState.Fps,InfoState.Ping),
            "Релиз: 1 декабря\nБезопасность: Нет стиллера\nСтатус: Ворк"
    elseif lang=="العربية" then
        return
            string.format("الاسم: %s\nعمر الحساب: %d يوم\nالمشغل: %s",LP.DisplayName,LP.AccountAge,tostring(InfoState.Exec)),
            string.format("الماب: %s\nالمتصلون في الماب: %s\nلاعبو السيرفر: %d / %d",InfoState.PlaceName,tostring(InfoState.PlaceOnline),pCount,maxP),
            string.format("الفريمات (FPS): %d FPS\nالبنق (Ping): %d ms",InfoState.Fps,InfoState.Ping),
            "الإصدار: 1 ديسمبر\nالأمان: بدون ستيلر\nالحالة: يعمل"
    else
        return
            string.format("Name: %s\nAccount Age: %d days\nExecutor: %s",LP.DisplayName,LP.AccountAge,tostring(InfoState.Exec)),
            string.format("Game: %s\nPlace Online: %s\nServer Players: %d / %d",InfoState.PlaceName,tostring(InfoState.PlaceOnline),pCount,maxP),
            string.format("My FPS: %d FPS\nMy Ping: %d ms",InfoState.Fps,InfoState.Ping),
            "Release: December 1\nSecurity: No Stealer\nStatus: Work"
    end
end

local d1,d2,d3,d4=BuildMainDescriptions()
UI.InfoPlayer=Tabs.Main:Paragraph({Title=Tr("InfoPlayer"),Desc=d1,Image="user",ImageSize=22})
UI.InfoPlace=Tabs.Main:Paragraph({Title=Tr("InfoPlace"),Desc=d2,Image="globe",ImageSize=22})
UI.InfoPerf=Tabs.Main:Paragraph({Title=Tr("InfoPerf"),Desc=d3,Image="activity",ImageSize=22})
UI.InfoScript=Tabs.Main:Paragraph({Title=Tr("InfoScript"),Desc=d4,Image="shield",ImageSize=22})

local function UpdateMainInfo()
    local pDesc,plDesc,pfDesc,sDesc=BuildMainDescriptions()
    pcall(function() if UI.InfoPlayer and UI.InfoPlayer.SetDesc then UI.InfoPlayer:SetDesc(pDesc) end end)
    pcall(function() if UI.InfoPlace and UI.InfoPlace.SetDesc then UI.InfoPlace:SetDesc(plDesc) end end)
    pcall(function() if UI.InfoPerf and UI.InfoPerf.SetDesc then UI.InfoPerf:SetDesc(pfDesc) end end)
    pcall(function() if UI.InfoScript and UI.InfoScript.SetDesc then UI.InfoScript:SetDesc(sDesc) end end)
end

local function GetChar(p)
    p=p or LP
    local c=p.Character
    if not c then return nil end
    return c,c:FindFirstChildOfClass("Humanoid"),c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso") or c:FindFirstChild("UpperTorso") or c.PrimaryPart
end

local FarmState={
    BV=nil,
    BG=nil,
    Yaw=0,
    SavedAutoRotate=nil,
    Container=nil,
    Cache={},
    LastScan=0,
    Visited=setmetatable({},{__mode="k"}),
    Counted=setmetatable({},{__mode="k"}),
    CurrentCoin=nil,
    CoinStart=0,
    CoinArrive=nil,
    WasFarming=false,
    WasHidden=false,
    LastSafeSurfacePos=nil,
    Syncing=false,
    Collected=0,
    DetectedMax=nil,
    BagHandled=false,
    LastBagCheck=0,
    CachedBagLbl=nil,
    CachedFullObj=nil,
    LobbyCF=nil,
    LastLobbyScan=0
}

local FlyState={BV=nil,BG=nil,Active=false}
local SavedCollide=setmetatable({},{__mode="k"})

local AntiFlingState={
    SavedParts=setmetatable({},{__mode="k"}),
    LastSafeCF=nil,
    Active=false
}

local InvisState={
    Swapped=false,
    SavedHRP=nil,
    SavedCF=nil,
    SavedVel=nil,
    SavedRot=nil,
    SavedTrans=setmetatable({},{__mode="k"})
}

local KillingAll,GrabbingGun,Flinging=false,false,false

local function SyncVoidProtection()
    local needNoVoid=(Flinging or S.Invisible or (S.AutoFarm and S.AutoFarmStyle=="Hidden")) and (not RT.Unloaded)
    if needNoVoid then
        pcall(function() W.FallenPartsDestroyHeight=0/0 end)
    else
        pcall(function() W.FallenPartsDestroyHeight=BaseDestroyHeight end)
    end
end

local function StopFarmBody()
    if FarmState.BV then pcall(function() FarmState.BV:Destroy() end) FarmState.BV=nil end
    if FarmState.BG then pcall(function() FarmState.BG:Destroy() end) FarmState.BG=nil end
    local _,h=GetChar()
    if h then
        if FarmState.SavedAutoRotate~=nil then
            pcall(function() h.AutoRotate=FarmState.SavedAutoRotate end)
            FarmState.SavedAutoRotate=nil
        else
            pcall(function() h.AutoRotate=true end)
        end
    end
end

local function LiftFromHidden()
    if not FarmState.WasHidden then return end
    FarmState.WasHidden=false
    local c,_,hrp=GetChar()
    if not c or not hrp then return end
    local refPos=FarmState.LastSafeSurfacePos or (hrp.Position+Vector3.new(0,10,0))
    local rp=RaycastParams.new()
    rp.FilterType=Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances={c}
    local hit=W:Raycast(Vector3.new(hrp.Position.X,refPos.Y+18,hrp.Position.Z),Vector3.new(0,-45,0),rp)
    local targetY=hit and (hit.Position.Y+3.5) or (refPos.Y+3.0)
    pcall(function()
        hrp.AssemblyLinearVelocity=Vector3.zero
        hrp.AssemblyAngularVelocity=Vector3.zero
        hrp.CFrame=CFrame.new(hrp.Position.X,targetY,hrp.Position.Z)*CFrame.Angles(0,FarmState.Yaw,0)
    end)
    FarmState.LastSafeSurfacePos=nil
end

local function StopFly()
    FlyState.Active=false
    if FlyState.BV then pcall(function() FlyState.BV:Destroy() end) FlyState.BV=nil end
    if FlyState.BG then pcall(function() FlyState.BG:Destroy() end) FlyState.BG=nil end
    local _,h=GetChar()
    if h then
        h.PlatformStand=false
        pcall(function() h:ChangeState(Enum.HumanoidStateType.GettingUp) end)
    end
end

local function RestoreCollisions()
    for part,orig in pairs(SavedCollide) do
        if part and part.Parent then
            pcall(function() part.CanCollide=orig end)
        end
    end
    table.clear(SavedCollide)
end

local function RestoreAntiFling()
    if not AntiFlingState.Active and next(AntiFlingState.SavedParts)==nil then return end
    for part,orig in pairs(AntiFlingState.SavedParts) do
        if part and part.Parent then
            pcall(function()
                part.CanCollide=orig.cc
                part.CustomPhysicalProperties=orig.cpp
            end)
        end
    end
    table.clear(AntiFlingState.SavedParts)
    AntiFlingState.LastSafeCF=nil
    AntiFlingState.Active=false
end

local function ApplyInvisTransparency(char,enable)
    if enable then
        if not char then return end
        for _,obj in ipairs(char:GetDescendants()) do
            if (obj:IsA("BasePart") or obj:IsA("Decal") or obj:IsA("Texture")) and obj.Name~="HumanoidRootPart" then
                if InvisState.SavedTrans[obj]==nil then
                    InvisState.SavedTrans[obj]=obj.LocalTransparencyModifier
                end
                if obj.LocalTransparencyModifier<0.55 then
                    obj.LocalTransparencyModifier=0.55
                end
            end
        end
    else
        for obj,orig in pairs(InvisState.SavedTrans) do
            if obj and obj.Parent then
                pcall(function() obj.LocalTransparencyModifier=orig end)
            end
        end
        table.clear(InvisState.SavedTrans)
    end
end

local function RestoreInvisFrame()
    if not InvisState.Swapped then return end
    InvisState.Swapped=false
    local hrp=InvisState.SavedHRP
    if hrp and hrp.Parent and InvisState.SavedCF then
        pcall(function()
            hrp.CFrame=InvisState.SavedCF
            if InvisState.SavedVel then hrp.AssemblyLinearVelocity=InvisState.SavedVel end
            if InvisState.SavedRot then hrp.AssemblyAngularVelocity=InvisState.SavedRot end
        end)
    end
    InvisState.SavedCF=nil
    InvisState.SavedVel=nil
    InvisState.SavedRot=nil
    InvisState.SavedHRP=nil
end

local function ApplyInvisUnderMap()
    if RT.Unloaded or not S.Invisible or Flinging or KillingAll or GrabbingGun or S.AutoFarm then
        RestoreInvisFrame()
        return
    end
    local c,h,hrp=GetChar()
    if not c or not h or not hrp or h.Health<=0 then
        RestoreInvisFrame()
        return
    end
    if InvisState.Swapped then RestoreInvisFrame() end
    local curCF=hrp.CFrame
    local curPos=curCF.Position
    InvisState.SavedHRP=hrp
    InvisState.SavedCF=curCF
    InvisState.SavedVel=hrp.AssemblyLinearVelocity
    InvisState.SavedRot=hrp.AssemblyAngularVelocity
    InvisState.Swapped=true

    -- Хитбокс быстро смещается под картой, но не опускается ниже безопасного порога войда
    local t=tick()*45
    local minSafeY=BaseDestroyHeight+65
    local offX=math.sin(t)*16
    local offZ=math.cos(t*1.37)*16
    local underY=math.max(minSafeY,curPos.Y-22+math.sin(t*1.9)*5)
    if curPos.Y-12>=minSafeY then
        underY=math.min(underY,curPos.Y-12)
    end

    pcall(function()
        hrp.CFrame=CFrame.new(curPos.X+offX,underY,curPos.Z+offZ)*CFrame.Angles(0,t*0.5,0)
        hrp.AssemblyLinearVelocity=Vector3.zero
        hrp.AssemblyAngularVelocity=Vector3.zero
    end)
end

pcall(function() RS:UnbindFromRenderStep("Unverse_InvisRestore") end)
RS:BindToRenderStep("Unverse_InvisRestore",Enum.RenderPriority.First.Value,function()
    if InvisState.Swapped then RestoreInvisFrame() end
end)

-- Lobby Detection & Teleport
local function FindLobbyCFrame()
    local now=tick()
    if FarmState.LobbyCF and (now-FarmState.LastLobbyScan)<8 then
        return FarmState.LobbyCF
    end
    FarmState.LastLobbyScan=now
    local lobby=W:FindFirstChild("Lobby") or W:FindFirstChild("LobbyMap") or W:FindFirstChild("LobbyModel")
    if lobby then
        local sp=lobby:FindFirstChild("Spawns",true) or lobby:FindFirstChild("SpawnLocation",true) or lobby:FindFirstChild("Spawn",true)
        if sp then
            local pt=sp:IsA("BasePart") and sp or sp:FindFirstChildWhichIsA("BasePart",true)
            if pt and pt.Position.Y>-50 then
                FarmState.LobbyCF=pt.CFrame
                return pt.CFrame
            end
        end
        local pt=lobby:IsA("BasePart") and lobby or lobby:FindFirstChildWhichIsA("BasePart",true)
        if pt and pt.Position.Y>-50 then
            FarmState.LobbyCF=pt.CFrame
            return pt.CFrame
        end
    end
    for _,obj in ipairs(W:GetDescendants()) do
        if (obj:IsA("SpawnLocation") or (obj:IsA("BasePart") and (obj.Name=="Lobby" or obj.Name=="LobbySpawn"))) and obj.Position.Y>-50 then
            FarmState.LobbyCF=obj.CFrame
            return obj.CFrame
        end
    end
    return FarmState.LobbyCF
end

local function IsInLobby(char)
    local hrp=char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso"))
    if not hrp then return false end
    local lcf=FindLobbyCFrame()
    if not lcf then return false end
    local diff=hrp.Position-lcf.Position
    return Vector2.new(diff.X,diff.Z).Magnitude<85 and math.abs(diff.Y)<35
end

local function TeleportToLobby()
    local c,h,hrp=GetChar()
    if not c or not h or not hrp or h.Health<=0 then return false end
    local lcf=FindLobbyCFrame()
    if not lcf then
        Notify(Tr("N_NoLobby"),2.5)
        return false
    end
    RestoreInvisFrame()
    StopFarmBody()
    StopFly()
    FarmState.WasHidden=false
    FarmState.LastSafeSurfacePos=nil
    pcall(function()
        h.PlatformStand=false
        hrp.AssemblyLinearVelocity=Vector3.zero
        hrp.AssemblyAngularVelocity=Vector3.zero
        hrp.CFrame=lcf+Vector3.new(0,3.5,0)
        h:ChangeState(Enum.HumanoidStateType.GettingUp)
    end)
    if not S.Noclip then RestoreCollisions() end
    SyncVoidProtection()
    return true
end

-- Role detection (shared between ESP, Fling Murder/Sheriff, and Grab Gun)
local RoleCache={}
local RoleRemote=nil

local function FindRoleRemote()
    if RoleRemote and RoleRemote.Parent then return RoleRemote end
    RoleRemote=RepS:FindFirstChild("GetPlayerData")
    if not RoleRemote then
        local remotes=RepS:FindFirstChild("Remotes")
        local gameplay=remotes and remotes:FindFirstChild("Gameplay")
        if gameplay then
            RoleRemote=gameplay:FindFirstChild("GetPlayerData")
        end
    end
    if not RoleRemote then
        RoleRemote=RepS:FindFirstChild("GetPlayerData",true)
    end
    return RoleRemote
end

local function RefreshRolesNow()
    local rem=FindRoleRemote()
    if rem and rem:IsA("RemoteFunction") then
        local ok,data=pcall(function() return rem:InvokeServer() end)
        if ok and type(data)=="table" then
            RoleCache=data
        end
    end
end

local function HasToolKeyword(container,kw)
    if not container then return false end
    for _,ch in ipairs(container:GetChildren()) do
        if ch:IsA("Tool") and ch.Name:lower():find(kw,1,true) then
            return true
        end
    end
    return false
end

local function GetPlayerRole(pl)
    if not pl then return "Innocent" end
    local info=RoleCache[pl.Name]
    if type(info)=="table" and not info.Dead and RoleColors[info.Role] then
        return info.Role
    end
    local c=pl.Character
    local bp=pl:FindFirstChildOfClass("Backpack")
    if HasToolKeyword(c,"knife") or HasToolKeyword(bp,"knife") then
        return "Murderer"
    end
    if HasToolKeyword(c,"gun") or HasToolKeyword(bp,"gun") or HasToolKeyword(c,"revolver") or HasToolKeyword(bp,"revolver") then
        return "Sheriff"
    end
    return "Innocent"
end

-- GunDrop Cache
local CachedGunDrop,CachedGunPart=nil,nil
local function ResolveGunPart(obj)
    if not obj or not obj.Parent then return nil end
    if obj:IsA("BasePart") then return obj end
    if obj:IsA("Model") then
        return obj.PrimaryPart or obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart",true)
    end
    return nil
end

local function IsValidGunDrop(obj)
    if not obj or not obj.Parent or not obj:IsDescendantOf(W) then return nil end
    if not obj.Name:lower():find("gundrop",1,true) then return nil end
    if not (obj:IsA("BasePart") or obj:IsA("Model")) then return nil end
    local p=ResolveGunPart(obj)
    if p and p.Position.Y>-50 then return p end
    return nil
end

local function RefreshGunDrop()
    if CachedGunDrop then
        local p=IsValidGunDrop(CachedGunDrop)
        if p then CachedGunPart=p return p end
        CachedGunDrop,CachedGunPart=nil,nil
    end
    local quick=W:FindFirstChild("GunDrop",true)
    if quick then
        local p=IsValidGunDrop(quick)
        if p then CachedGunDrop,CachedGunPart=quick,p return p end
    end
    for _,obj in ipairs(W:GetDescendants()) do
        local p=IsValidGunDrop(obj)
        if p then CachedGunDrop,CachedGunPart=obj,p return p end
    end
    return nil
end

Track(W.DescendantAdded:Connect(function(obj)
    if RT.Unloaded then return end
    if obj.Name:lower():find("gundrop",1,true) and (obj:IsA("BasePart") or obj:IsA("Model")) then
        task.defer(function()
            if RT.Unloaded then return end
            local p=IsValidGunDrop(obj)
            if p then CachedGunDrop,CachedGunPart=obj,p end
        end)
    end
end))

Track(W.DescendantRemoving:Connect(function(obj)
    if obj==CachedGunDrop or obj==CachedGunPart then
        CachedGunDrop,CachedGunPart=nil,nil
    end
end))

local function FindKnife()
    local c=LP.Character
    local bp=LP:FindFirstChildOfClass("Backpack")
    local function match(tool)
        if not tool or not tool:IsA("Tool") then return false end
        local n=tool.Name:lower()
        return n=="knife"
            or n:find("knife",1,true)~=nil
            or n:find("blade",1,true)~=nil
            or n:find("scythe",1,true)~=nil
            or tool:FindFirstChild("Stab",true)~=nil
            or tool:FindFirstChild("KnifeLocal",true)~=nil
            or tool:FindFirstChild("Slash",true)~=nil
    end
    if c then
        for _,t in ipairs(c:GetChildren()) do if match(t) then return t end end
    end
    if bp then
        for _,t in ipairs(bp:GetChildren()) do if match(t) then return t end end
    end
    return nil
end

local function HasGunTool(pl)
    pl=pl or LP
    local c=pl.Character
    local bp=pl:FindFirstChildOfClass("Backpack")
    local function isGun(t)
        if not t or not t:IsA("Tool") then return false end
        local n=t.Name:lower()
        if n:find("knife",1,true) or n:find("blade",1,true) or n:find("scythe",1,true) then return false end
        return n=="gun"
            or n=="revolver"
            or n:find("gun",1,true)~=nil
            or n:find("revolver",1,true)~=nil
            or t:FindFirstChild("ShootGun",true)~=nil
            or t:FindFirstChild("CreateBeam",true)~=nil
    end
    if c then
        for _,t in ipairs(c:GetChildren()) do if isGun(t) then return true end end
    end
    if bp then
        for _,t in ipairs(bp:GetChildren()) do if isGun(t) then return true end end
    end
    return false
end

local function FindPlayerByRole(matchHero)
    RefreshRolesNow()
    for _,pl in ipairs(P:GetPlayers()) do
        if pl~=LP then
            local role=GetPlayerRole(pl)
            local isMatch=(not matchHero and role=="Murderer") or (matchHero and (role=="Sheriff" or role=="Hero" or HasGunTool(pl)))
            if isMatch then
                local tc,th,thrp=GetChar(pl)
                if tc and th and thrp and th.Health>0 and thrp.Position.Y>-50 and not IsInLobby(tc) then
                    return pl
                end
            end
        end
    end
    return nil
end

local function FindAliveSheriff()
    return FindPlayerByRole(true)
end

-- Core Shitaro Fling loop
local function DoShitaroFlingLoop(validTargets,returnCF,perTargetTime,ensureVoidDeath)
    local c,h,hrp=GetChar()
    if not c or not h or not hrp or h.Health<=0 then return end

    RestoreInvisFrame()
    RestoreAntiFling()
    Flinging=true
    SyncVoidProtection()
    StopFarmBody()
    StopFly()
    RestoreCollisions()

    for _,pt in ipairs(c:GetDescendants()) do
        if pt:IsA("BasePart") and (pt.Name=="HumanoidRootPart" or pt.Name=="Torso" or pt.Name=="UpperTorso" or pt.Name=="LowerTorso" or pt.Name=="Head") then
            pcall(function() pt.CanCollide=true end)
        end
    end

    local oldCamSubj=W.CurrentCamera and W.CurrentCamera.CameraSubject
    local bv=nil
    pcall(function()
        h:SetStateEnabled(Enum.HumanoidStateType.Seated,false)
        h.PlatformStand=false
        bv=Instance.new("BodyVelocity")
        bv.Name="Unverse_FlingBV"
        bv.Parent=hrp
        bv.Velocity=Vector3.new(9e8,9e8,9e8)
        bv.MaxForce=Vector3.new(1/0,1/0,1/0)
    end)

    local function FPos(basePart,offset,ang)
        local cf=CFrame.new(basePart.Position)*offset*ang
        pcall(function()
            hrp.CFrame=cf
            if c.PrimaryPart then c:SetPrimaryPartCFrame(cf) end
            hrp.Velocity=Vector3.new(9e7,9e7*10,9e7)
            hrp.RotVelocity=Vector3.new(9e8,9e8,9e8)
            hrp.AssemblyLinearVelocity=Vector3.new(9e7,9e7*10,9e7)
            hrp.AssemblyAngularVelocity=Vector3.new(9e8,9e8,9e8)
        end)
    end

    for _,tp in ipairs(validTargets) do
        if RT.Unloaded or not Flinging then break end
        c,h,hrp=GetChar()
        if not c or not h or not hrp or h.Health<=0 then break end
        local tc,th,thrp=GetChar(tp)
        local tHead=tc and tc:FindFirstChild("Head")
        if tc and th and thrp and th.Health>0 and tp.Parent==P then
            local basePart=thrp
            if tHead and (tHead.Position-thrp.Position).Magnitude>5 then
                basePart=tHead
            end
            local startTargetPos=basePart.Position
            pcall(function()
                if W.CurrentCamera then
                    W.CurrentCamera.CameraSubject=tHead or th
                end
            end)
            local angle=0
            local highVelHits=0
            local tStart=tick()
            repeat
                if RT.Unloaded or not Flinging or not hrp.Parent or not basePart.Parent or not th.Parent or th.Health<=0 or tp.Parent~=P then
                    break
                end
                local velMag=basePart.Velocity.Magnitude
                if ensureVoidDeath then
                    if basePart.Position.Y<-110 or ((basePart.Position-startTargetPos).Magnitude>280 and velMag>200) then
                        break
                    end
                    if velMag>800 then
                        highVelHits+=1
                        if highVelHits>=3 then break end
                    else
                        highVelHits=0
                    end
                elseif velMag>500 then
                    break
                end

                if velMag<50 then
                    angle=angle+100
                    FPos(basePart,CFrame.new(0,1.5,0)+th.MoveDirection*velMag/1.25,CFrame.Angles(math.rad(angle),0,0))
                    task.wait()
                    FPos(basePart,CFrame.new(0,-1.5,0)+th.MoveDirection*velMag/1.25,CFrame.Angles(math.rad(angle),0,0))
                    task.wait()
                    FPos(basePart,CFrame.new(2.25,1.5,-2.25)+th.MoveDirection*velMag/1.25,CFrame.Angles(math.rad(angle),0,0))
                    task.wait()
                    FPos(basePart,CFrame.new(-2.25,-1.5,2.25)+th.MoveDirection*velMag/1.25,CFrame.Angles(math.rad(angle),0,0))
                    task.wait()
                    FPos(basePart,CFrame.new(0,1.5,0)+th.MoveDirection,CFrame.Angles(math.rad(angle),0,0))
                    task.wait()
                    FPos(basePart,CFrame.new(0,-1.5,0)+th.MoveDirection,CFrame.Angles(math.rad(angle),0,0))
                    task.wait()
                else
                    FPos(basePart,CFrame.new(0,1.5,th.WalkSpeed),CFrame.Angles(math.rad(90),0,0))
                    task.wait()
                    FPos(basePart,CFrame.new(0,-1.5,-th.WalkSpeed),CFrame.Angles(0,0,0))
                    task.wait()
                    FPos(basePart,CFrame.new(0,1.5,th.WalkSpeed),CFrame.Angles(math.rad(90),0,0))
                    task.wait()
                    FPos(basePart,CFrame.new(0,1.5,velMag/1.25),CFrame.Angles(math.rad(90),0,0))
                    task.wait()
                    FPos(basePart,CFrame.new(0,-1.5,-velMag/1.25),CFrame.Angles(0,0,0))
                    task.wait()
                    FPos(basePart,CFrame.new(0,1.5,velMag/1.25),CFrame.Angles(math.rad(90),0,0))
                    task.wait()
                    FPos(basePart,CFrame.new(0,-1.5,0),CFrame.Angles(math.rad(90),0,0))
                    task.wait()
                    FPos(basePart,CFrame.new(0,-1.5,0),CFrame.Angles(0,0,0))
                    task.wait()
                    FPos(basePart,CFrame.new(0,-1.5,0),CFrame.Angles(math.rad(-90),0,0))
                    task.wait()
                    FPos(basePart,CFrame.new(0,-1.5,0),CFrame.Angles(0,0,0))
                    task.wait()
                end
            until basePart.Parent~=tc or tick()>tStart+perTargetTime
        end
    end

    if bv then pcall(function() bv:Destroy() end) end
    c,h,hrp=GetChar()
    pcall(function()
        if h then
            h:SetStateEnabled(Enum.HumanoidStateType.Seated,true)
            if W.CurrentCamera then W.CurrentCamera.CameraSubject=h end
        elseif W.CurrentCamera and oldCamSubj then
            W.CurrentCamera.CameraSubject=oldCamSubj
        end
    end)

    if returnCF and c and hrp and hrp.Parent then
        local settleStart=tick()
        repeat
            pcall(function()
                hrp.CFrame=returnCF*CFrame.new(0,0.5,0)
                if c.PrimaryPart then c:SetPrimaryPartCFrame(returnCF*CFrame.new(0,0.5,0)) end
                if h then h:ChangeState(Enum.HumanoidStateType.GettingUp) end
                for _,x in ipairs(c:GetChildren()) do
                    if x:IsA("BasePart") then
                        x.Velocity=Vector3.zero
                        x.RotVelocity=Vector3.zero
                        x.AssemblyLinearVelocity=Vector3.zero
                        x.AssemblyAngularVelocity=Vector3.zero
                    end
                end
            end)
            task.wait()
        until (hrp.Position-returnCF.Position).Magnitude<25 or (tick()-settleStart)>0.8 or not hrp.Parent or RT.Unloaded
    elseif c and hrp and hrp.Parent then
        pcall(function()
            for _,x in ipairs(c:GetChildren()) do
                if x:IsA("BasePart") then
                    x.Velocity=Vector3.zero
                    x.RotVelocity=Vector3.zero
                    x.AssemblyLinearVelocity=Vector3.zero
                    x.AssemblyAngularVelocity=Vector3.zero
                end
            end
        end)
    end

    Flinging=false
    SyncVoidProtection()
end

local function ShitaroFling(targets)
    if Flinging or KillingAll or GrabbingGun or RT.Unloaded then return end
    local valid={}
    for _,tp in ipairs(targets) do
        if tp and tp~=LP and tp.Parent==P then
            local tc,th,thrp=GetChar(tp)
            if tc and th and thrp and th.Health>0 then
                table.insert(valid,tp)
            end
        end
    end
    if #valid==0 then
        Notify(Tr("N_NoTarget"),2.5)
        return
    end
    local _,h,hrp=GetChar()
    if not h or not hrp or h.Health<=0 then return end
    RestoreInvisFrame()
    local oldPos=hrp.CFrame
    local perTargetTime=(#valid>1) and 1.1 or 2.0
    task.spawn(function()
        pcall(DoShitaroFlingLoop,valid,oldPos,perTargetTime,true)
    end)
end

-- Knife Remote Firing
local function FireKnifeRemotesOnly(knife,targetHrp,handle)
    pcall(function() knife:Activate() end)
    for _,d in ipairs(knife:GetDescendants()) do
        if d:IsA("RemoteEvent") then
            local n=d.Name:lower()
            if n=="stab" or n=="slash" or n:find("stab",1,true) or n:find("slash",1,true) or n:find("hit",1,true) then
                pcall(function()
                    d:FireServer("Down")
                    d:FireServer("Slash")
                    if targetHrp then
                        d:FireServer(targetHrp)
                        d:FireServer(targetHrp.Position)
                    end
                end)
            end
        elseif d:IsA("RemoteFunction") and targetHrp then
            local n=d.Name:lower()
            if n:find("stab",1,true) or n:find("hit",1,true) then
                pcall(function() d:InvokeServer(targetHrp) end)
            end
        end
    end
    if targetHrp and handle and type(firetouchinterest)=="function" then
        pcall(function()
            firetouchinterest(targetHrp,handle,0)
            firetouchinterest(targetHrp,handle,1)
        end)
    end
end

local function FireKnifeRemotesBring(knife,targetHrp,handle,restoreTarget)
    local oldCF=restoreTarget and targetHrp and targetHrp.CFrame or nil
    local oldCol=restoreTarget and targetHrp and targetHrp.CanCollide or nil
    if targetHrp and handle then
        pcall(function()
            targetHrp.CanCollide=false
            targetHrp.CFrame=handle.CFrame*CFrame.new(0,0,-1.0)
        end)
    end
    FireKnifeRemotesOnly(knife,targetHrp,handle)
    if restoreTarget and targetHrp and oldCF and targetHrp.Parent then
        pcall(function()
            targetHrp.CFrame=oldCF
            if oldCol~=nil then targetHrp.CanCollide=oldCol end
        end)
    end
end

local function RunKillAll(forceMode)
    if KillingAll or GrabbingGun or Flinging or RT.Unloaded then return end
    local c,h,hrp=GetChar()
    if not c or not h or not hrp or h.Health<=0 then return end
    local knife=FindKnife()
    if not knife then
        if not forceMode then Notify(Tr("N_NoKnife"),2.5) end
        return
    end
    local mode=forceMode or S.KillAllType or "Remote Events"
    RestoreInvisFrame()
    KillingAll=true
    StopFarmBody()
    task.spawn(function()
        local origCF=hrp.CFrame
        pcall(function()
            if knife.Parent~=c then
                pcall(function() h:EquipTool(knife) end)
                local eqStart=tick()
                while knife.Parent~=c and (tick()-eqStart)<0.25 and not RT.Unloaded do
                    task.wait(0.03)
                end
                if knife.Parent~=c then
                    pcall(function() knife.Parent=c end)
                    task.wait(0.03)
                end
            end
            local handle=knife:FindFirstChild("Handle") or knife:FindFirstChildWhichIsA("BasePart") or hrp

            if mode=="Remote Events" then
                for _=1,3 do
                    if RT.Unloaded or not KillingAll then break end
                    pcall(function() knife:Activate() end)
                    for _,pl in ipairs(P:GetPlayers()) do
                        if RT.Unloaded or not KillingAll then break end
                        if pl~=LP then
                            local tc,th,thrp=GetChar(pl)
                            if tc and th and thrp and th.Health>0 and thrp.Position.Y>-50 and not IsInLobby(tc) then
                                FireKnifeRemotesOnly(knife,thrp,handle)
                            end
                        end
                    end
                    RS.Heartbeat:Wait()
                end
            elseif mode=="Teleport" then
                h.PlatformStand=false
                for _,pl in ipairs(P:GetPlayers()) do
                    if RT.Unloaded or not KillingAll then break end
                    if pl~=LP then
                        local tc,th,thrp=GetChar(pl)
                        if tc and th and thrp and th.Health>0 and thrp.Position.Y>-50 and not IsInLobby(tc) then
                            local t0=tick()
                            while th.Health>0 and thrp.Parent and (tick()-t0)<0.38 and not RT.Unloaded do
                                hrp.AssemblyLinearVelocity=Vector3.zero
                                hrp.AssemblyAngularVelocity=Vector3.zero
                                hrp.CFrame=CFrame.lookAt(thrp.Position-thrp.CFrame.LookVector*1.8,thrp.Position)
                                FireKnifeRemotesOnly(knife,thrp,handle)
                                RS.Heartbeat:Wait()
                            end
                        end
                    end
                end
                if hrp and hrp.Parent then
                    hrp.AssemblyLinearVelocity=Vector3.zero
                    hrp.AssemblyAngularVelocity=Vector3.zero
                    hrp.CFrame=origCF
                end
            elseif mode=="Bring" then
                h.PlatformStand=false
                for _,pl in ipairs(P:GetPlayers()) do
                    if RT.Unloaded or not KillingAll then break end
                    if pl~=LP then
                        local tc,th,thrp=GetChar(pl)
                        if tc and th and thrp and th.Health>0 and thrp.Position.Y>-50 and not IsInLobby(tc) then
                            local savedCF,savedCol=thrp.CFrame,thrp.CanCollide
                            local t0=tick()
                            while th.Health>0 and thrp.Parent and (tick()-t0)<0.38 and not RT.Unloaded do
                                hrp.AssemblyLinearVelocity=Vector3.zero
                                hrp.AssemblyAngularVelocity=Vector3.zero
                                FireKnifeRemotesBring(knife,thrp,handle,false)
                                RS.Heartbeat:Wait()
                            end
                            if th.Health>0 and thrp.Parent then
                                pcall(function()
                                    thrp.CFrame=savedCF
                                    thrp.CanCollide=savedCol
                                end)
                            end
                        end
                    end
                end
            end
        end)
        KillingAll=false
        SyncVoidProtection()
    end)
end

local function RunGrabGun()
    if GrabbingGun or KillingAll or Flinging or RT.Unloaded then return end
    local c,h,hrp=GetChar()
    if not c or not h or not hrp or h.Health<=0 then return end
    if FindKnife() then
        Notify(Tr("N_MurdererGun"),2.5)
        return
    end
    if HasGunTool(LP) then
        Notify(Tr("N_HaveGun"),2.5)
        return
    end

    RestoreInvisFrame()
    local inRound=not IsInLobby(c)
    local sheriff=inRound and FindAliveSheriff() or nil
    local gunPart=RefreshGunDrop()

    if not sheriff and not gunPart then
        Notify(Tr("N_NoGun"),2.5)
        return
    end

    GrabbingGun=true
    StopFarmBody()
    task.spawn(function()
        local origCF=hrp.CFrame
        pcall(function()
            if sheriff then
                Notify(Tr("N_FlingSheriff"),1.8)
                DoShitaroFlingLoop({sheriff},origCF,2.5,true)
                if RT.Unloaded then return end
                local waitStart=tick()
                repeat
                    c,h,hrp=GetChar()
                    if not c or not h or not hrp or h.Health<=0 or HasGunTool(LP) then break end
                    gunPart=RefreshGunDrop()
                    if gunPart then break end
                    RS.Heartbeat:Wait()
                until (tick()-waitStart)>2.5 or RT.Unloaded
            end

            c,h,hrp=GetChar()
            if not c or not h or not hrp or h.Health<=0 or HasGunTool(LP) or RT.Unloaded then return end
            gunPart=gunPart or RefreshGunDrop()
            if not gunPart then
                Notify(Tr("N_NoGun"),2.5)
                return
            end

            h.PlatformStand=false
            local t0=tick()
            while not RT.Unloaded and GrabbingGun and hrp.Parent and h.Parent and h.Health>0 and (tick()-t0)<1.5 do
                if HasGunTool(LP) or not gunPart.Parent or not gunPart:IsDescendantOf(W) then
                    break
                end
                hrp.AssemblyLinearVelocity=Vector3.zero
                hrp.AssemblyAngularVelocity=Vector3.zero
                hrp.CFrame=CFrame.new(gunPart.Position+Vector3.new(0,1.2,0))
                if type(firetouchinterest)=="function" then
                    pcall(function()
                        firetouchinterest(hrp,gunPart,0)
                        firetouchinterest(hrp,gunPart,1)
                    end)
                end
                RS.Heartbeat:Wait()
            end
        end)

        c,h,hrp=GetChar()
        if c and hrp and hrp.Parent and h and h.Parent and h.Health>0 then
            for _=1,4 do
                pcall(function()
                    for _,x in ipairs(c:GetChildren()) do
                        if x:IsA("BasePart") then
                            x.Velocity=Vector3.zero
                            x.RotVelocity=Vector3.zero
                            x.AssemblyLinearVelocity=Vector3.zero
                            x.AssemblyAngularVelocity=Vector3.zero
                        end
                    end
                    hrp.CFrame=origCF
                end)
                RS.Heartbeat:Wait()
            end
        end
        Flinging=false
        GrabbingGun=false
        SyncVoidProtection()
    end)
end

-- Kill Aura Ring
local KillAuraPart,KillAuraStrokeTop,KillAuraStrokeBot,KillAuraFrameTop,KillAuraFrameBot=nil,nil,nil,nil,nil
local LastKillAuraR,LastKillAuraTick=0,0
local KillAuraRay=RaycastParams.new()
KillAuraRay.FilterType=Enum.RaycastFilterType.Exclude
KillAuraRay.IgnoreWater=true

local function DestroyKillAuraCircle()
    if KillAuraPart then
        pcall(function() KillAuraPart:Destroy() end)
        KillAuraPart=nil
        KillAuraStrokeTop,KillAuraStrokeBot=nil,nil
        KillAuraFrameTop,KillAuraFrameBot=nil,nil
        LastKillAuraR=0
    end
end

local function CreateRingFace(part,face)
    local sg=Instance.new("SurfaceGui")
    sg.Face=face
    sg.AlwaysOnTop=false
    sg.LightInfluence=0
    sg.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize
    sg.CanvasSize=Vector2.new(1024,1024)
    sg.ClipsDescendants=false
    sg.ZOffset=1
    sg.Parent=part

    local fr=Instance.new("Frame",sg)
    fr.AnchorPoint=Vector2.new(0.5,0.5)
    fr.Position=UDim2.fromScale(0.5,0.5)
    fr.Size=UDim2.new(1,-18,1,-18)
    fr.BackgroundTransparency=1
    fr.BorderSizePixel=0
    Instance.new("UICorner",fr).CornerRadius=UDim.new(1,0)

    local st=Instance.new("UIStroke",fr)
    st.Color=Color3.fromRGB(255,255,255)
    st.Transparency=0.12
    st.Thickness=8
    st.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
    return fr,st
end

local function EnsureKillAuraCircle()
    if KillAuraPart and KillAuraPart.Parent then return end
    DestroyKillAuraCircle()
    local old=W:FindFirstChild("Unverse_KillAuraRing")
    if old then pcall(function() old:Destroy() end) end
    local part=Instance.new("Part")
    part.Name="Unverse_KillAuraRing"
    part.Anchored=true
    part.CanCollide=false
    part.CanQuery=false
    part.CanTouch=false
    part.CastShadow=false
    part.Transparency=1
    part.Size=Vector3.new(30,0.05,30)
    part.Parent=W
    KillAuraFrameTop,KillAuraStrokeTop=CreateRingFace(part,Enum.NormalId.Top)
    KillAuraFrameBot,KillAuraStrokeBot=CreateRingFace(part,Enum.NormalId.Bottom)
    KillAuraPart=part
    LastKillAuraR=0
end

local function UpdateKillAuraCircle()
    if RT.Unloaded or not S.ShowKillAuraRadius then
        if KillAuraPart then DestroyKillAuraCircle() end
        return
    end
    local c,h,hrp=GetChar()
    if not c or not h or not hrp or h.Health<=0 then
        if KillAuraPart then DestroyKillAuraCircle() end
        return
    end
    EnsureKillAuraCircle()
    local r=math.clamp(tonumber(S.KillAuraRadius) or 15,5,60)
    if r~=LastKillAuraR then
        LastKillAuraR=r
        local diam=r*2
        KillAuraPart.Size=Vector3.new(diam,0.05,diam)
        local linePx=math.clamp(1024*(0.28/diam),3,24)
        local inset=math.ceil(linePx*2+4)
        if KillAuraFrameTop then KillAuraFrameTop.Size=UDim2.new(1,-inset,1,-inset) end
        if KillAuraFrameBot then KillAuraFrameBot.Size=UDim2.new(1,-inset,1,-inset) end
        if KillAuraStrokeTop then KillAuraStrokeTop.Thickness=linePx end
        if KillAuraStrokeBot then KillAuraStrokeBot.Thickness=linePx end
    end
    KillAuraRay.FilterDescendantsInstances={c,KillAuraPart}
    local hit=W:Raycast(hrp.Position,Vector3.new(0,-7,0),KillAuraRay)
    local floorY=hit and hit.Position.Y or (hrp.Position.Y-2.8)
    KillAuraPart.CFrame=CFrame.new(hrp.Position.X,floorY+0.08,hrp.Position.Z)
end

-- Combat Tab
UI.KillAll=Tabs.Combat:Button({Title=Tr("KillAll"),Callback=function()
    RunKillAll()
end})
UI.KillAllType=Tabs.Combat:Dropdown({
    Title=Tr("KillAllType"),
    Values={"Remote Events","Teleport","Bring"},
    Value="Remote Events",
    Multi=false,
    AllowNone=false,
    Callback=function(v)
        local p=type(v)=="table" and (v.Value or v[1]) or v
        if p=="Remote Events" or p=="Teleport" or p=="Bring" then
            S.KillAllType=p
        end
    end
})
UI.KillAura=Tabs.Combat:Toggle({Title=Tr("KillAura"),Value=false,Callback=function(v)
    S.KillAura=v
end})
UI.KillAuraRadius=Tabs.Combat:Slider({Title=Tr("KillAuraRadius"),Step=1,Value={Min=5,Max=60,Default=15},Callback=function(v)
    S.KillAuraRadius=math.clamp(tonumber(v) or 15,5,60)
    UpdateKillAuraCircle()
end})
UI.ShowKillAuraRadius=Tabs.Combat:Toggle({Title=Tr("ShowKillAuraRadius"),Value=false,Callback=function(v)
    S.ShowKillAuraRadius=v
    UpdateKillAuraCircle()
end})

Loader.Set(78,"Loading visuals",88)

-- Visuals Tab
local SavedSky,SavedLight={},nil
local Skies={
    ["Cloudy Horizon"]={"144933338","144931530","144933262","144933244","144933299","144931564",13.5,Color3.fromRGB(155,180,210),Color3.fromRGB(170,195,225)},
    ["Azure Sky"]={"570557514","570557775","570557559","570557620","570557672","570557727",12.5,Color3.fromRGB(145,185,240),Color3.fromRGB(160,200,245)},
    ["Starry Night"]={"12064107","12064152","12064121","12063984","12064115","12064131",0.5,Color3.fromRGB(95,115,155),Color3.fromRGB(115,135,175)},
    ["Anime Clouds"]={"600830446","600831635","600832720","600886090","600833862","600835177",14.0,Color3.fromRGB(165,190,235),Color3.fromRGB(180,205,245)},
    ["Realistic Sunset"]={"323494035","323494368","323494130","323494252","323494067","323493360",17.2,Color3.fromRGB(195,155,135),Color3.fromRGB(215,170,145)},
    ["Sun Glare"]={"271042516","271077243","271042556","271042310","271042467","271077958",14.5,Color3.fromRGB(180,190,205),Color3.fromRGB(200,210,225)},
    ["Cosmic Nebula"]={"159454299","159454296","159454293","159454286","159454300","159454288",14.0,Color3.fromRGB(145,125,190),Color3.fromRGB(160,140,205)},
    ["Deep Space"]={"149397692","149397686","149397697","149397684","149397688","149397690",0.0,Color3.fromRGB(85,95,125),Color3.fromRGB(105,115,145)},
    ["Midnight Aurora"]={"1370717244","1370717336","1370717438","1370717567","1370717697","1370717835",1.2,Color3.fromRGB(90,145,140),Color3.fromRGB(110,165,160)},
    ["Sakura Sky"]={"271042516","271077243","271042556","271042310","271042467","271077958",17.5,Color3.fromRGB(215,165,195),Color3.fromRGB(235,185,215)},
    ["Blood Sky"]={"401664839","401664862","401664901","401664936","401664968","401665003",0.2,Color3.fromRGB(175,85,85),Color3.fromRGB(195,100,100)},
    ["Golden Twilight"]={"187713366","187713376","187713381","187713384","187713391","187713396",17.8,Color3.fromRGB(205,165,120),Color3.fromRGB(225,185,135)}
}

local function UpdateSky()
    if not S.Skybox then
        local cur=L:FindFirstChild("Unverse_Sky") if cur then cur:Destroy() end
        for _,o in ipairs(SavedSky) do if o then o.Parent=L end end
        table.clear(SavedSky)
        if SavedLight then
            L.Ambient,L.OutdoorAmbient,L.ClockTime,L.FogEnd=SavedLight[1],SavedLight[2],SavedLight[3],SavedLight[4]
        end
        SavedLight=nil
        return
    end
    if not SavedLight then
        SavedLight={L.Ambient,L.OutdoorAmbient,L.ClockTime,L.FogEnd}
    end
    for _,ch in ipairs(L:GetChildren()) do
        if ch.Name~="Unverse_Sky" and (ch:IsA("Sky") or ch:IsA("Atmosphere") or ch:IsA("Clouds")) then
            table.insert(SavedSky,ch)
            ch.Parent=nil
        end
    end
    local d=Skies[S.SkyStyle] or Skies["Cloudy Horizon"]
    local sky=L:FindFirstChild("Unverse_Sky") or Instance.new("Sky",L)
    sky.Name="Unverse_Sky"
    local pfx="http://www.roblox.com/asset/?id="
    sky.SkyboxBk,sky.SkyboxDn,sky.SkyboxFt,sky.SkyboxLf,sky.SkyboxRt,sky.SkyboxUp=pfx..d[1],pfx..d[2],pfx..d[3],pfx..d[4],pfx..d[5],pfx..d[6]
    sky.StarCount,sky.SunAngularSize,sky.MoonAngularSize=((S.SkyStyle=="Starry Night" or S.SkyStyle=="Deep Space") and 3000 or 0),16,11
    L.ClockTime,L.FogEnd=d[7],100000
    L.Ambient,L.OutdoorAmbient=d[8],d[9]
end

Track(L.ChildAdded:Connect(function(ch)
    if S.Skybox and not RT.Unloaded and ch.Name~="Unverse_Sky" and (ch:IsA("Sky") or ch:IsA("Atmosphere") or ch:IsA("Clouds")) then
        task.defer(function()
            if S.Skybox and ch and ch.Parent==L then
                table.insert(SavedSky,ch)
                ch.Parent=nil
            end
        end)
    end
end))

local function IsAnyEspEnabled()
    return S.EspBox or S.EspTracers
end

local function IsAnyGunEspEnabled()
    return S.EspGun or S.EspFillGun or S.EspDistanceGun or S.EspNameGun or S.EspLineGun
end

local SavedNameProps=setmetatable({},{__mode="k"})
local function SyncDefaultNames()
    local hide=S.EspBox and S.EspName and not RT.Unloaded
    for _,pl in ipairs(P:GetPlayers()) do
        if pl~=LP then
            local _,h=GetChar(pl)
            if h then
                if hide then
                    if not SavedNameProps[h] then
                        SavedNameProps[h]={dt=h.DisplayDistanceType,nd=h.NameDisplayDistance}
                    end
                    if h.DisplayDistanceType~=Enum.HumanoidDisplayDistanceType.None then
                        h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
                    end
                    if h.NameDisplayDistance~=0 then
                        h.NameDisplayDistance=0
                    end
                elseif SavedNameProps[h] then
                    local orig=SavedNameProps[h]
                    SavedNameProps[h]=nil
                    pcall(function()
                        h.DisplayDistanceType=orig.dt
                        h.NameDisplayDistance=orig.nd
                    end)
                end
            end
        end
    end
end

task.spawn(function()
    while not RT.Unloaded do
        if S.EspBox and S.EspFillBox and S.ColoredEsp then
            RefreshRolesNow()
        end
        task.wait(1.25)
    end
end)

task.spawn(function()
    while not RT.Unloaded do
        if IsAnyGunEspEnabled() then
            RefreshGunDrop()
        end
        task.wait(0.45)
    end
end)

for _,r in ipairs({GuiRoot(),CG,LP:FindFirstChild("PlayerGui")}) do
    if r then
        pcall(function()
            local old=r:FindFirstChild("Unverse_EspOverlay")
            if old then old:Destroy() end
        end)
    end
end

local EspGui=Instance.new("ScreenGui",GuiRoot())
EspGui.Name,EspGui.IgnoreGuiInset,EspGui.ResetOnSpawn,EspGui.DisplayOrder="Unverse_EspOverlay",true,false,990
local EspPool={}

local function CreateEspEntry()
    local root=Instance.new("Frame")
    root.Name="UV_EspBox"
    root.BackgroundTransparency=1
    root.BorderSizePixel=0
    root.Visible=false
    root.Parent=EspGui

    local fill=Instance.new("Frame",root)
    fill.Name="Fill"
    fill.Size=UDim2.fromScale(1,1)
    fill.BorderSizePixel=0
    fill.BackgroundColor3=FILL_COLOR
    fill.BackgroundTransparency=FILL_TRANSPARENCY
    fill.ZIndex=1
    fill.Visible=false

    local corners={}
    for i=1,8 do
        local cf=Instance.new("Frame",root)
        cf.BorderSizePixel=0
        cf.ZIndex=3
        cf.Visible=false
        corners[i]=cf
    end

    local hpBg=Instance.new("Frame",root)
    hpBg.Name="HpBg"
    hpBg.BackgroundColor3=Color3.new(0,0,0)
    hpBg.BackgroundTransparency=0.65
    hpBg.BorderSizePixel=0
    hpBg.ZIndex=2
    hpBg.Visible=false
    local hpFill=Instance.new("Frame",hpBg)
    hpFill.Name="HpFill"
    hpFill.AnchorPoint=Vector2.new(0,1)
    hpFill.Position=UDim2.fromScale(0,1)
    hpFill.Size=UDim2.fromScale(1,1)
    hpFill.BorderSizePixel=0
    hpFill.ZIndex=3

    local nameLbl=Instance.new("TextLabel",root)
    nameLbl.Name="NameLbl"
    nameLbl.AnchorPoint=Vector2.new(0.5,1)
    nameLbl.Size=UDim2.fromOffset(220,16)
    nameLbl.BackgroundTransparency=1
    nameLbl.Font=Enum.Font.GothamMedium
    nameLbl.TextSize=12
    nameLbl.TextStrokeColor3=Color3.new(0,0,0)
    nameLbl.TextStrokeTransparency=0.65
    nameLbl.ZIndex=4
    nameLbl.Visible=false

    local distLbl=Instance.new("TextLabel",root)
    distLbl.Name="DistLbl"
    distLbl.AnchorPoint=Vector2.new(0.5,0)
    distLbl.Size=UDim2.fromOffset(220,14)
    distLbl.BackgroundTransparency=1
    distLbl.Font=Enum.Font.GothamBold
    distLbl.TextSize=10
    distLbl.TextColor3=Color3.fromRGB(245,245,250)
    distLbl.TextStrokeColor3=Color3.new(0,0,0)
    distLbl.TextStrokeTransparency=0.65
    distLbl.ZIndex=4
    distLbl.Visible=false

    local tracer=Instance.new("Frame",EspGui)
    tracer.Name="UV_Tracer"
    tracer.AnchorPoint=Vector2.new(0.5,0.5)
    tracer.BorderSizePixel=0
    tracer.ZIndex=1
    tracer.Visible=false

    return {
        Root=root,
        Fill=fill,
        Corners=corners,
        HpBg=hpBg,
        HpFill=hpFill,
        NameLbl=nameLbl,
        DistLbl=distLbl,
        Tracer=tracer
    }
end

local GunEsp=CreateEspEntry()
GunEsp.Root.Name="UV_GunEspBox"
GunEsp.Tracer.Name="UV_GunTracer"
GunEsp.HpBg:Destroy()

local function HideAllEsp()
    for _,e in ipairs(EspPool) do
        e.Root.Visible=false
        e.Tracer.Visible=false
    end
end

local function HideGunEsp()
    GunEsp.Root.Visible=false
    GunEsp.Tracer.Visible=false
end

UI.Skybox=Tabs.Visuals:Toggle({Title=Tr("Skybox"),Value=false,Callback=function(v) S.Skybox=v UpdateSky() end})
UI.SkyStyle=Tabs.Visuals:Dropdown({Title=Tr("SkyStyle"),Values={"Cloudy Horizon","Azure Sky","Starry Night","Anime Clouds","Realistic Sunset","Sun Glare","Cosmic Nebula","Deep Space","Midnight Aurora","Sakura Sky","Blood Sky","Golden Twilight"},Value="Cloudy Horizon",Multi=false,AllowNone=false,Callback=function(v) S.SkyStyle=v if S.Skybox then UpdateSky() end end})
UI.EspBox=Tabs.Visuals:Toggle({Title=Tr("EspBox"),Value=false,Callback=function(v)
    S.EspBox=v
    SyncDefaultNames()
    if not IsAnyEspEnabled() then HideAllEsp() end
end})
UI.EspFillBox=Tabs.Visuals:Toggle({Title=Tr("EspFillBox"),Value=false,Callback=function(v) S.EspFillBox=v end})
UI.ColoredEsp=Tabs.Visuals:Toggle({Title=Tr("ColoredEsp"),Value=false,Callback=function(v) S.ColoredEsp=v end})
UI.EspName=Tabs.Visuals:Toggle({Title=Tr("EspName"),Value=false,Callback=function(v)
    S.EspName=v
    SyncDefaultNames()
end})
UI.EspDistance=Tabs.Visuals:Toggle({Title=Tr("EspDistance"),Value=false,Callback=function(v) S.EspDistance=v end})
UI.EspHealthBar=Tabs.Visuals:Toggle({Title=Tr("EspHealthBar"),Value=false,Callback=function(v) S.EspHealthBar=v end})
UI.EspTracers=Tabs.Visuals:Toggle({Title=Tr("EspTracers"),Value=false,Callback=function(v) S.EspTracers=v if not IsAnyEspEnabled() then HideAllEsp() end end})
UI.EspMaxDistance=Tabs.Visuals:Slider({Title=Tr("EspMaxDistance"),Step=25,Value={Min=50,Max=2000,Default=1000},Callback=function(v)
    S.EspMaxDistance=math.clamp(tonumber(v) or 1000,50,2000)
end})
UI.EspGun=Tabs.Visuals:Toggle({Title=Tr("EspGun"),Value=false,Callback=function(v)
    S.EspGun=v
    if v then RefreshGunDrop() end
    if not IsAnyGunEspEnabled() then HideGunEsp() end
end})
UI.EspFillGun=Tabs.Visuals:Toggle({Title=Tr("EspFillGun"),Value=false,Callback=function(v)
    S.EspFillGun=v
    if v then RefreshGunDrop() end
    if not IsAnyGunEspEnabled() then HideGunEsp() end
end})
UI.EspDistanceGun=Tabs.Visuals:Toggle({Title=Tr("EspDistanceGun"),Value=false,Callback=function(v)
    S.EspDistanceGun=v
    if v then RefreshGunDrop() end
    if not IsAnyGunEspEnabled() then HideGunEsp() end
end})
UI.EspNameGun=Tabs.Visuals:Toggle({Title=Tr("EspNameGun"),Value=false,Callback=function(v)
    S.EspNameGun=v
    if v then RefreshGunDrop() end
    if not IsAnyGunEspEnabled() then HideGunEsp() end
end})
UI.EspLineGun=Tabs.Visuals:Toggle({Title=Tr("EspLineGun"),Value=false,Callback=function(v)
    S.EspLineGun=v
    if v then RefreshGunDrop() end
    if not IsAnyGunEspEnabled() then HideGunEsp() end
end})

-- Player Tab
local function TriggerJump(h,hrp)
    h.UseJumpPower=true
    h.JumpPower=S.JumpPower
    h.Jump=true
    h:ChangeState(Enum.HumanoidStateType.Jumping)
    local vel=hrp.AssemblyLinearVelocity
    if vel.Y<S.JumpPower*0.85 then
        hrp.AssemblyLinearVelocity=Vector3.new(vel.X,S.JumpPower,vel.Z)
    end
end

local function StartFly()
    local c,h,hrp=GetChar()
    if not c or not h or not hrp or h.Health<=0 then return end
    StopFly()
    FlyState.Active=true
    local bg=Instance.new("BodyGyro")
    bg.P=9e4
    bg.MaxTorque=Vector3.new(9e9,9e9,9e9)
    bg.CFrame=hrp.CFrame
    bg.Parent=hrp
    local bv=Instance.new("BodyVelocity")
    bv.Velocity=Vector3.zero
    bv.MaxForce=Vector3.new(9e9,9e9,9e9)
    bv.Parent=hrp
    FlyState.BG=bg
    FlyState.BV=bv
    h.PlatformStand=true
end

UI.WalkSpeed=Tabs.Player:Slider({Title=Tr("WalkSpeed"),Step=1,Value={Min=10,Max=100,Default=16},Callback=function(v)
    S.WalkSpeed=math.clamp(tonumber(v) or 16,10,100)
    local _,h=GetChar()
    if h then h.WalkSpeed=S.WalkSpeed end
end})

UI.JumpPower=Tabs.Player:Slider({Title=Tr("JumpPower"),Step=1,Value={Min=40,Max=200,Default=50},Callback=function(v)
    S.JumpPower=math.clamp(tonumber(v) or 50,40,200)
    local _,h=GetChar()
    if h then
        h.UseJumpPower=true
        h.JumpPower=S.JumpPower
    end
end})

UI.FlySpeed=Tabs.Player:Slider({Title=Tr("FlySpeed"),Step=1,Value={Min=15,Max=150,Default=50},Callback=function(v)
    S.FlySpeed=math.clamp(tonumber(v) or 50,15,150)
end})

UI.Fly=Tabs.Player:Toggle({Title=Tr("Fly"),Value=false,Callback=function(v)
    S.Fly=v
    if v then StartFly() else StopFly() end
end})

UI.Noclip=Tabs.Player:Toggle({Title=Tr("Noclip"),Value=false,Callback=function(v)
    S.Noclip=v
    if not v then RestoreCollisions() end
end})

UI.AirJump=Tabs.Player:Toggle({Title=Tr("AirJump"),Value=false,Callback=function(v)
    S.AirJump=v
end})

UI.AutoJump=Tabs.Player:Toggle({Title=Tr("AutoJump"),Value=false,Callback=function(v)
    S.AutoJump=v
end})

Track(UIS.JumpRequest:Connect(function()
    if RT.Unloaded or not S.AirJump or S.Fly or S.AutoFarm or Flinging then return end
    local _,h,hrp=GetChar()
    if h and hrp and h.Health>0 then
        TriggerJump(h,hrp)
    end
end))

Track(RS.Stepped:Connect(function()
    if RT.Unloaded then return end

    -- Anti Fling (Shitaro / Infinite Yield style)
    if S.AntiFling and not Flinging and not KillingAll and not GrabbingGun then
        AntiFlingState.Active=true
        for _,pl in ipairs(P:GetPlayers()) do
            if pl~=LP and pl.Character then
                for _,d in ipairs(pl.Character:GetDescendants()) do
                    if d:IsA("BasePart") then
                        if not AntiFlingState.SavedParts[d] then
                            AntiFlingState.SavedParts[d]={cc=d.CanCollide,cpp=d.CustomPhysicalProperties}
                        end
                        if d.CanCollide then d.CanCollide=false end
                        if d.Velocity.Magnitude>50 or d.RotVelocity.Magnitude>50 or d.AssemblyLinearVelocity.Magnitude>50 or d.AssemblyAngularVelocity.Magnitude>50 then
                            d.Velocity=Vector3.zero
                            d.RotVelocity=Vector3.zero
                            d.AssemblyLinearVelocity=Vector3.zero
                            d.AssemblyAngularVelocity=Vector3.zero
                            pcall(function() d.CustomPhysicalProperties=PhysicalProperties.new(0,0,0) end)
                        end
                    end
                end
            end
        end
    elseif AntiFlingState.Active and not S.AntiFling then
        RestoreAntiFling()
    end

    if Flinging then return end
    if S.Noclip or S.AutoFarm or KillingAll or GrabbingGun then
        local c,_,hrp=GetChar()
        if c then
            for _,part in ipairs(c:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide then
                    SavedCollide[part]=true
                    part.CanCollide=false
                end
            end
            if S.AutoFarm and not KillingAll and not GrabbingGun and hrp then
                hrp.AssemblyLinearVelocity=Vector3.zero
                hrp.AssemblyAngularVelocity=Vector3.zero
            end
        end
    elseif next(SavedCollide) then
        RestoreCollisions()
    end
end))

-- Fling Tab
local SelectedFlingNames={}

local function GetOtherPlayerNames()
    local list={}
    for _,pl in ipairs(P:GetPlayers()) do
        if pl~=LP then table.insert(list,pl.Name) end
    end
    table.sort(list)
    if #list==0 then table.insert(list,"No Players") end
    return list
end

local function SetFlingSelection(v)
    table.clear(SelectedFlingNames)
    if type(v)=="string" then
        if v~="" and v~="No Players" then
            table.insert(SelectedFlingNames,v)
        end
    elseif type(v)=="table" then
        local isArray=false
        for k,_ in pairs(v) do
            if type(k)=="number" then isArray=true break end
        end
        if isArray then
            for _,name in ipairs(v) do
                if type(name)=="string" and name~="" and name~="No Players" then
                    table.insert(SelectedFlingNames,name)
                end
            end
        else
            for name,enabled in pairs(v) do
                if type(name)=="string" and enabled==true and name~="No Players" then
                    table.insert(SelectedFlingNames,name)
                end
            end
        end
    end
end

UI.FlingMurder=Tabs.Fling:Button({Title=Tr("FlingMurder"),Callback=function()
    local m=FindPlayerByRole(false)
    if m then
        ShitaroFling({m})
    else
        Notify(Tr("N_NoMurder"),2.5)
    end
end})

UI.FlingSheriff=Tabs.Fling:Button({Title=Tr("FlingSheriff"),Callback=function()
    local s=FindPlayerByRole(true)
    if s then
        ShitaroFling({s})
    else
        Notify(Tr("N_NoSheriff"),2.5)
    end
end})

UI.FlingAll=Tabs.Fling:Button({Title=Tr("FlingAll"),Callback=function()
    local all={}
    for _,pl in ipairs(P:GetPlayers()) do
        if pl~=LP then table.insert(all,pl) end
    end
    ShitaroFling(all)
end})

UI.FlingSelected=Tabs.Fling:Button({Title=Tr("FlingSelected"),Callback=function()
    local list={}
    for _,name in ipairs(SelectedFlingNames) do
        local pl=P:FindFirstChild(name)
        if pl and pl~=LP then
            table.insert(list,pl)
        end
    end
    ShitaroFling(list)
end})

UI.FlingList=Tabs.Fling:Dropdown({
    Title=Tr("FlingList"),
    Values=GetOtherPlayerNames(),
    Value={},
    Multi=true,
    AllowNone=true,
    Callback=SetFlingSelection
})

local function RefreshFlingList()
    local names=GetOtherPlayerNames()
    local validMap={}
    for _,n in ipairs(names) do validMap[n]=true end
    for i=#SelectedFlingNames,1,-1 do
        if not validMap[SelectedFlingNames[i]] then
            table.remove(SelectedFlingNames,i)
        end
    end
    pcall(function()
        if UI.FlingList and UI.FlingList.Refresh then
            UI.FlingList:Refresh(names)
        end
    end)
end

Track(P.PlayerAdded:Connect(function()
    task.wait(0.2)
    if not RT.Unloaded then RefreshFlingList() end
end))

Track(P.PlayerRemoving:Connect(function()
    task.wait(0.1)
    if not RT.Unloaded then RefreshFlingList() end
end))

UI.TouchFling=Tabs.Fling:Toggle({Title=Tr("TouchFling"),Value=false,Callback=function(v)
    S.TouchFling=v
end})

UI.KlickFling=Tabs.Fling:Toggle({Title=Tr("KlickFling"),Value=false,Callback=function(v)
    S.KlickFling=v
end})

task.spawn(function()
    local movel=0.1
    while not RT.Unloaded do
        RS.Heartbeat:Wait()
        if S.TouchFling and not Flinging and not KillingAll and not GrabbingGun and not S.AutoFarm and not S.Invisible then
            local c,h,hrp=GetChar()
            if c and h and hrp and h.Health>0 then
                local vel=hrp.Velocity
                pcall(function() hrp.Velocity=vel*10000+Vector3.new(0,10000,0) end)
                RS.RenderStepped:Wait()
                if c and c.Parent and hrp and hrp.Parent then
                    pcall(function() hrp.Velocity=vel end)
                end
                RS.Stepped:Wait()
                if c and c.Parent and hrp and hrp.Parent then
                    pcall(function() hrp.Velocity=vel+Vector3.new(0,movel,0) end)
                    movel=movel*-1
                end
            end
        end
    end
end)

Track(UIS.InputBegan:Connect(function(input,gameProcessed)
    if RT.Unloaded or not S.KlickFling or gameProcessed then return end
    if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
    if Flinging or KillingAll or GrabbingGun then return end
    local cam=W.CurrentCamera
    if not cam then return end
    local pos=input.Position
    local ray=cam:ScreenPointToRay(pos.X,pos.Y)
    local rp=RaycastParams.new()
    rp.FilterType=Enum.RaycastFilterType.Exclude
    local c=LP.Character
    if c then rp.FilterDescendantsInstances={c} end
    local hit=W:Raycast(ray.Origin,ray.Direction*1000,rp)
    if hit and hit.Instance then
        local model=hit.Instance:FindFirstAncestorOfClass("Model")
        while model and model~=W do
            local pl=P:GetPlayerFromCharacter(model)
            if pl and pl~=LP then
                ShitaroFling({pl})
                return
            end
            model=model.Parent and model.Parent:FindFirstAncestorOfClass("Model")
        end
    end
end))

-- Misc Tab (Grab Gun, Anti Fling, Invisible)
UI.GrabGun=Tabs.Misc:Button({Title=Tr("GrabGun"),Callback=function()
    RunGrabGun()
end})

UI.AntiFling=Tabs.Misc:Toggle({Title=Tr("AntiFling"),Value=false,Callback=function(v)
    S.AntiFling=v
    if not v then
        RestoreAntiFling()
    end
end})

UI.Invisible=Tabs.Misc:Toggle({Title=Tr("Invisible"),Value=false,Callback=function(v)
    S.Invisible=v
    SyncVoidProtection()
    if v then
        ApplyInvisTransparency(LP.Character,true)
    else
        RestoreInvisFrame()
        ApplyInvisTransparency(LP.Character,false)
    end
end})

-- Auto Farm Helpers & Bag-Full Detection
local function ResetFarmRoundState()
    FarmState.Collected=0
    FarmState.BagHandled=false
    FarmState.CurrentCoin=nil
    FarmState.CoinArrive=nil
    table.clear(FarmState.Counted)
    table.clear(FarmState.Visited)
end

Track(LP.CharacterAdded:Connect(function(char)
    ResetFarmRoundState()
    RestoreInvisFrame()
    FarmState.WasHidden=false
    FarmState.LastSafeSurfacePos=nil
    AntiFlingState.LastSafeCF=nil
    if S.Invisible then
        task.defer(function()
            if S.Invisible and not RT.Unloaded then
                ApplyInvisTransparency(char,true)
            end
        end)
    end
end))

local function IsBagTextAncestor(obj)
    local cur=obj
    local depth=0
    while cur and depth<5 do
        local n=cur.Name:lower()
        if n:find("health",1,true) or n:find("xp",1,true) or n:find("level",1,true) or n:find("quest",1,true) or n:find("round",1,true) then
            return false
        end
        if n:find("coin",1,true) or n:find("candy",1,true) or n:find("bag",1,true) or n:find("beach",1,true) or n:find("snow",1,true) or n:find("egg",1,true) or n:find("token",1,true) or n:find("event",1,true) then
            return true
        end
        cur=cur.Parent
        depth+=1
    end
    return false
end

local function IsBagFull()
    local pg=LP:FindFirstChildOfClass("PlayerGui")
    local mainGui=pg and pg:FindFirstChild("MainGUI")
    if mainGui then
        if FarmState.CachedFullObj and FarmState.CachedFullObj.Parent then
            local fo=FarmState.CachedFullObj
            if fo:IsA("GuiObject") and fo.Visible and IsBagTextAncestor(fo) then
                return true
            end
        end
        if FarmState.CachedBagLbl and FarmState.CachedBagLbl.Parent and FarmState.CachedBagLbl:IsA("TextLabel") then
            local lbl=FarmState.CachedBagLbl
            local cur,mx=lbl.Text:match("^(%d+)%s*/%s*(%d+)$")
            if cur and mx then
                local cn,mn=tonumber(cur),tonumber(mx)
                if cn and mn and mn>=10 then
                    FarmState.DetectedMax=mn
                    if cn>=mn then return true end
                end
            elseif lbl.Text:lower():find("full",1,true) and lbl.Visible then
                return true
            end
        end
        for _,obj in ipairs(mainGui:GetDescendants()) do
            if obj:IsA("TextLabel") and obj.Visible then
                local cur,mx=obj.Text:match("^(%d+)%s*/%s*(%d+)$")
                if cur and mx then
                    local cn,mn=tonumber(cur),tonumber(mx)
                    if cn and mn and (mn==40 or mn==50 or (mn>=10 and IsBagTextAncestor(obj))) then
                        FarmState.CachedBagLbl=obj
                        FarmState.DetectedMax=mn
                        if cn>=mn then return true end
                    end
                elseif obj.Name=="Full" and IsBagTextAncestor(obj) then
                    FarmState.CachedFullObj=obj
                    return true
                end
            elseif obj.Name=="Full" and obj:IsA("GuiObject") and obj.Visible and IsBagTextAncestor(obj) then
                FarmState.CachedFullObj=obj
                return true
            end
        end
    end
    if FarmState.DetectedMax then
        return FarmState.Collected>=FarmState.DetectedMax
    end
    return FarmState.Collected>=50
end

local function IsCoinValid(part)
    if not part or not part.Parent or not part:IsA("BasePart") then return false end
    local exp=FarmState.Visited[part]
    if exp and tick()<exp then return false end
    if part:GetAttribute("Collected")==true then return false end
    local visual=part:FindFirstChild("CoinVisual")
    if visual then
        if visual:IsA("BasePart") then
            if visual.Transparency>=0.9 then return false end
        else
            local anyVis=false
            for _,v in ipairs(visual:GetDescendants()) do
                if v:IsA("BasePart") and v.Transparency<0.9 then anyVis=true break end
            end
            if not anyVis then return false end
        end
    elseif not part:FindFirstChildOfClass("TouchTransmitter") and part.Transparency>=0.9 then
        return false
    end
    return true
end

local function RefreshCoinCache()
    local prev=FarmState.Container
    if not FarmState.Container or not FarmState.Container.Parent then
        FarmState.Container=W:FindFirstChild("CoinContainer",true)
        if FarmState.Container~=prev then
            ResetFarmRoundState()
        end
    end
    table.clear(FarmState.Cache)
    if not FarmState.Container then return end
    for _,obj in ipairs(FarmState.Container:GetChildren()) do
        if obj:IsA("BasePart") then
            local n=obj.Name:lower()
            if n=="coin_server" or n=="coin" or n=="candy" or n:find("coin",1,true) or n:find("candy",1,true) then
                if IsCoinValid(obj) then table.insert(FarmState.Cache,obj) end
            end
        elseif obj:IsA("Model") then
            local p=obj:FindFirstChild("Coin_Server") or obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
            if p and IsCoinValid(p) then table.insert(FarmState.Cache,p) end
        end
    end
    if #FarmState.Cache==0 then
        for _,d in ipairs(FarmState.Container:GetDescendants()) do
            if d:IsA("BasePart") then
                local n=d.Name:lower()
                if (n=="coin_server" or n=="coin" or n=="candy") and IsCoinValid(d) then
                    table.insert(FarmState.Cache,d)
                end
            end
        end
    end
end

local function GetNearestCachedCoin(origin)
    local now=tick()
    if (now-FarmState.LastScan)>=0.25 or not FarmState.Container or not FarmState.Container.Parent then
        FarmState.LastScan=now
        RefreshCoinCache()
    end
    if FarmState.CurrentCoin and IsCoinValid(FarmState.CurrentCoin) and (now-FarmState.CoinStart)<=5.0 then
        return FarmState.CurrentCoin
    elseif FarmState.CurrentCoin and IsCoinValid(FarmState.CurrentCoin) and (now-FarmState.CoinStart)>5.0 then
        FarmState.Visited[FarmState.CurrentCoin]=now+6
        FarmState.CurrentCoin=nil
    end
    local best,bestDist=nil,math.huge
    for i=1,#FarmState.Cache do
        local coin=FarmState.Cache[i]
        if IsCoinValid(coin) then
            local dist=(coin.Position-origin).Magnitude
            if dist<bestDist then
                bestDist=dist
                best=coin
            end
        end
    end
    if best~=FarmState.CurrentCoin then
        FarmState.CurrentCoin=best
        FarmState.CoinStart=now
        FarmState.CoinArrive=nil
    end
    return best
end

local function StopAutoFarm(skipLift)
    FarmState.CurrentCoin=nil
    FarmState.CoinArrive=nil
    StopFarmBody()
    local _,h,hrp=GetChar()
    if hrp then
        hrp.AssemblyLinearVelocity=Vector3.zero
        hrp.AssemblyAngularVelocity=Vector3.zero
        if skipLift then
            FarmState.WasHidden=false
            FarmState.LastSafeSurfacePos=nil
        elseif FarmState.WasHidden then
            LiftFromHidden()
        elseif FarmState.WasFarming then
            hrp.CFrame=CFrame.new(hrp.Position)*CFrame.Angles(0,FarmState.Yaw,0)
        end
    end
    if h and not S.Fly then
        h.PlatformStand=false
        pcall(function() h:ChangeState(Enum.HumanoidStateType.GettingUp) end)
    end
    FarmState.WasFarming=false
    SyncVoidProtection()
end

-- Buttons Tab: overlay floating buttons
for _,r in ipairs({GuiRoot(),CG,LP:FindFirstChild("PlayerGui")}) do
    if r then
        for _,gn in ipairs({"Unverse_KillAllBtnGui","Unverse_AutoFarmBtnGui","Unverse_GrabGunBtnGui"}) do
            pcall(function()
                local old=r:FindFirstChild(gn)
                if old then old:Destroy() end
            end)
        end
    end
end

local CachedMenuGui,CachedMenuFrame=nil,nil
local function FindWindUIMainFrame()
    for _,r in ipairs({GuiRoot(),CG,LP:FindFirstChild("PlayerGui")}) do
        if r then
            local okKids,kids=pcall(function() return r:GetChildren() end)
            if okKids and kids then
                for _,scr in ipairs(kids) do
                    if scr:IsA("ScreenGui") and scr.Name~="Unverse_Loader" and scr.Name~="Unverse_EspOverlay" and scr.Name~="Unverse_KillAllBtnGui" and scr.Name~="Unverse_AutoFarmBtnGui" and scr.Name~="Unverse_GrabGunBtnGui" then
                        local okDesc,descs=pcall(function() return scr:GetDescendants() end)
                        if okDesc and descs then
                            for _,d in ipairs(descs) do
                                if d:IsA("TextLabel") and d.Text=="Unverse" then
                                    local top=d
                                    while top.Parent and top.Parent~=scr do
                                        top=top.Parent
                                    end
                                    if top:IsA("GuiObject") and (top.AbsoluteSize.X>=250 or top.Size.X.Offset>=250) then
                                        return scr,top
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return nil,nil
end

local function IsMenuOpen()
    if Window and type(Window)=="table" then
        if Window.Closed==true then return false end
        local ui=Window.UIElements
        if type(ui)=="table" and typeof(ui.Main)=="Instance" and ui.Main:IsA("GuiObject") then
            local main=ui.Main
            local sg=main:FindFirstAncestorOfClass("ScreenGui")
            if sg and sg.DisplayOrder<50 then sg.DisplayOrder=50 end
            local cur=main
            while cur and cur:IsA("GuiObject") do
                if not cur.Visible then return false end
                if cur:IsA("CanvasGroup") and cur.GroupTransparency>=0.95 then return false end
                cur=cur.Parent
            end
            if main.AbsoluteSize.X<200 or main.AbsoluteSize.Y<120 then return false end
            return true
        end
    end
    if not CachedMenuFrame or not CachedMenuFrame.Parent then
        CachedMenuGui,CachedMenuFrame=FindWindUIMainFrame()
    end
    if CachedMenuGui and CachedMenuGui.Parent and CachedMenuGui.DisplayOrder<50 then
        CachedMenuGui.DisplayOrder=50
    end
    if CachedMenuFrame and CachedMenuFrame.Parent then
        local cur=CachedMenuFrame
        while cur and cur:IsA("GuiObject") do
            if not cur.Visible then return false end
            if cur:IsA("CanvasGroup") and cur.GroupTransparency>=0.95 then return false end
            cur=cur.Parent
        end
        if CachedMenuFrame.AbsoluteSize.X<200 or CachedMenuFrame.AbsoluteSize.Y<120 then return false end
        return true
    end
    return false
end

local function CreateOverlayButton(guiName,btnText,startPos,isPinnedFn,onClickFn,textSize)
    local gui=Instance.new("ScreenGui")
    gui.Name=guiName
    gui.IgnoreGuiInset=true
    gui.ResetOnSpawn=false
    gui.DisplayOrder=1
    gui.Enabled=false
    gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    gui.Parent=GuiRoot()

    local btn=Instance.new("TextButton")
    btn.Name="CircleBtn"
    btn.Size=UDim2.fromOffset(78,78)
    btn.Position=startPos
    btn.BackgroundColor3=Color3.fromRGB(6,6,8)
    btn.BackgroundTransparency=0.35
    btn.BorderSizePixel=0
    btn.AutoButtonColor=false
    btn.Text=""
    btn.Active=true
    btn.ClipsDescendants=true
    btn.Parent=gui

    Instance.new("UICorner",btn).CornerRadius=UDim.new(1,0)

    local bgGrad=Instance.new("UIGradient",btn)
    bgGrad.Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0,Color3.fromRGB(28,28,34)),
        ColorSequenceKeypoint.new(1,Color3.fromRGB(0,0,0))
    })
    bgGrad.Rotation=135

    local lbl=Instance.new("TextLabel",btn)
    lbl.Name="Label"
    lbl.Size=UDim2.fromScale(1,1)
    lbl.BackgroundTransparency=1
    lbl.Font=Enum.Font.GothamBlack
    lbl.Text=btnText
    lbl.TextSize=textSize or 14
    lbl.TextColor3=Color3.fromRGB(255,255,255)
    lbl.TextStrokeTransparency=1
    lbl.TextXAlignment=Enum.TextXAlignment.Center
    lbl.TextYAlignment=Enum.TextYAlignment.Center
    lbl.ZIndex=2

    local lblGrad=Instance.new("UIGradient",lbl)
    lblGrad.Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),
        ColorSequenceKeypoint.new(0.55,Color3.fromRGB(232,235,244)),
        ColorSequenceKeypoint.new(1,Color3.fromRGB(178,184,198))
    })
    lblGrad.Rotation=90

    local scale=Instance.new("UIScale",btn)
    scale.Scale=1

    local dragging,moved,activeInput,lastClick=false,false,nil,0
    local dragStart,pressPos

    Track(btn.InputBegan:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
            dragging=true
            moved=false
            activeInput=input
            dragStart=input.Position
            pressPos=btn.Position
            pcall(function()
                TwS:Create(scale,TweenInfo.new(0.08,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Scale=0.93}):Play()
            end)
        end
    end))

    Track(UIS.InputChanged:Connect(function(input)
        if not dragging or RT.Unloaded or isPinnedFn() then return end
        local isDragType=(input==activeInput) or (input.UserInputType==Enum.UserInputType.MouseMovement and activeInput and activeInput.UserInputType==Enum.UserInputType.MouseButton1)
        if not isDragType then return end
        local delta=input.Position-dragStart
        if delta.Magnitude>10 then moved=true end
        if moved then
            local cam=W.CurrentCamera
            local vp=cam and cam.ViewportSize or Vector2.new(1280,720)
            local absX=math.clamp(pressPos.X.Scale*vp.X+pressPos.X.Offset+delta.X,0,math.max(0,vp.X-78))
            local absY=math.clamp(pressPos.Y.Scale*vp.Y+pressPos.Y.Offset+delta.Y,0,math.max(0,vp.Y-78))
            btn.Position=UDim2.fromOffset(absX,absY)
        end
    end))

    local function FinishPress(input)
        if not dragging then return end
        if input==activeInput or input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
            local wasMoved=moved
            dragging=false
            moved=false
            activeInput=nil
            pcall(function()
                TwS:Create(scale,TweenInfo.new(0.12,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
            end)
            if (not wasMoved or isPinnedFn()) and gui.Enabled and not RT.Unloaded then
                local now=tick()
                if (now-lastClick)>=0.12 then
                    lastClick=now
                    task.spawn(onClickFn)
                end
            end
        end
    end

    Track(btn.InputEnded:Connect(FinishPress))
    Track(UIS.InputEnded:Connect(FinishPress))

    return {Gui=gui,Btn=btn,Label=lbl,Grad=lblGrad}
end

local KillAllOverlay,AutoFarmOverlay,GrabGunOverlay

local function PulseOverlayBtn(ov)
    if not ov or not ov.Btn then return end
    pcall(function()
        ov.Btn.BackgroundTransparency=0.15
        task.delay(0.12,function()
            if ov and ov.Btn then
                TwS:Create(ov.Btn,TweenInfo.new(0.15),{BackgroundTransparency=0.35}):Play()
            end
        end)
    end)
end

local function UpdateFarmBtnVisual()
    if not AutoFarmOverlay then return end
    if S.AutoFarm then
        AutoFarmOverlay.Btn.BackgroundTransparency=0.18
        AutoFarmOverlay.Grad.Color=ColorSequence.new({
            ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),
            ColorSequenceKeypoint.new(1,Color3.fromRGB(240,242,250))
        })
    else
        AutoFarmOverlay.Btn.BackgroundTransparency=0.35
        AutoFarmOverlay.Grad.Color=ColorSequence.new({
            ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),
            ColorSequenceKeypoint.new(0.55,Color3.fromRGB(232,235,244)),
            ColorSequenceKeypoint.new(1,Color3.fromRGB(178,184,198))
        })
    end
end

local function SyncOverlayButtons()
    local menuOpen=IsMenuOpen()
    if KillAllOverlay and KillAllOverlay.Gui then
        KillAllOverlay.Gui.Enabled=(S.KillAllBtn==true) and (not menuOpen) and (not RT.Unloaded)
    end
    if AutoFarmOverlay and AutoFarmOverlay.Gui then
        AutoFarmOverlay.Gui.Enabled=(S.AutoFarmBtn==true) and (not menuOpen) and (not RT.Unloaded)
    end
    if GrabGunOverlay and GrabGunOverlay.Gui then
        GrabGunOverlay.Gui.Enabled=(S.GrabGunBtn==true) and (not menuOpen) and (not RT.Unloaded)
    end
    UpdateFarmBtnVisual()
end

KillAllOverlay=CreateOverlayButton(
    "Unverse_KillAllBtnGui",
    "Kill All",
    UDim2.new(0.84,-39,0.24,-39),
    function() return S.PinKillAllBtn end,
    function()
        PulseOverlayBtn(KillAllOverlay)
        RunKillAll()
    end,
    14
)

AutoFarmOverlay=CreateOverlayButton(
    "Unverse_AutoFarmBtnGui",
    "Farm",
    UDim2.new(0.84,-39,0.48,-39),
    function() return S.PinAutoFarmBtn end,
    function()
        S.AutoFarm=not S.AutoFarm
        if not S.AutoFarm then StopAutoFarm() else SyncVoidProtection() end
        FarmState.Syncing=true
        pcall(function() if UI.AutoFarm and UI.AutoFarm.Set then UI.AutoFarm:Set(S.AutoFarm) end end)
        FarmState.Syncing=false
        UpdateFarmBtnVisual()
    end,
    14
)

GrabGunOverlay=CreateOverlayButton(
    "Unverse_GrabGunBtnGui",
    "Grab Gun",
    UDim2.new(0.84,-39,0.72,-39),
    function() return S.PinGrabGunBtn end,
    function()
        PulseOverlayBtn(GrabGunOverlay)
        RunGrabGun()
    end,
    12
)

UI.KillAllBtn=Tabs.Buttons:Toggle({Title=Tr("KillAllBtn"),Value=false,Callback=function(v)
    S.KillAllBtn=v
    SyncOverlayButtons()
end})

UI.PinKillAllBtn=Tabs.Buttons:Toggle({Title=Tr("PinKillAllBtn"),Value=false,Callback=function(v)
    S.PinKillAllBtn=v
end})

UI.AutoFarmBtn=Tabs.Buttons:Toggle({Title=Tr("AutoFarmBtn"),Value=false,Callback=function(v)
    S.AutoFarmBtn=v
    SyncOverlayButtons()
end})

UI.PinAutoFarmBtn=Tabs.Buttons:Toggle({Title=Tr("PinAutoFarmBtn"),Value=false,Callback=function(v)
    S.PinAutoFarmBtn=v
end})

UI.GrabGunBtn=Tabs.Buttons:Toggle({Title=Tr("GrabGunBtn"),Value=false,Callback=function(v)
    S.GrabGunBtn=v
    SyncOverlayButtons()
end})

UI.PinGrabGunBtn=Tabs.Buttons:Toggle({Title=Tr("PinGrabGunBtn"),Value=false,Callback=function(v)
    S.PinGrabGunBtn=v
end})

-- Auto Farm Tab: Auto Farm -> Auto Farm Mode -> Auto Farm Style -> Auto Farm Speed -> Auto Kill All -> Auto Tp On Lobby
UI.AutoFarm=Tabs.AutoFarm:Toggle({Title=Tr("AutoFarmToggle"),Value=false,Callback=function(v)
    if FarmState.Syncing then return end
    S.AutoFarm=v
    if not v then StopAutoFarm() else SyncVoidProtection() end
    UpdateFarmBtnVisual()
end})

UI.AutoFarmMode=Tabs.AutoFarm:Dropdown({Title=Tr("AutoFarmMode"),Values={"On Back","Standing"},Value="On Back",Multi=false,AllowNone=false,Callback=function(v)
    local p=type(v)=="table" and (v.Value or v[1]) or v
    if p=="On Back" or p=="Standing" then S.AutoFarmMode=p end
end})

UI.AutoFarmStyle=Tabs.AutoFarm:Dropdown({Title=Tr("AutoFarmStyle"),Values={"Ordinary","Hidden"},Value="Ordinary",Multi=false,AllowNone=false,Callback=function(v)
    local p=type(v)=="table" and (v.Value or v[1]) or v
    if p=="Ordinary" or p=="Hidden" then
        S.AutoFarmStyle=p
        if p~="Hidden" and FarmState.WasHidden then
            LiftFromHidden()
        end
        SyncVoidProtection()
    end
end})

UI.AutoFarmSpeed=Tabs.AutoFarm:Slider({Title=Tr("AutoFarmSpeed"),Step=0.1,Value={Min=12,Max=24,Default=23.7},Callback=function(v)
    S.AutoFarmSpeed=math.clamp(tonumber(v) or 23.7,12,24)
end})

UI.AutoKillAll=Tabs.AutoFarm:Toggle({Title=Tr("AutoKillAll"),Value=false,Callback=function(v)
    S.AutoKillAll=v
end})

UI.AutoTpOnLobby=Tabs.AutoFarm:Toggle({Title=Tr("AutoTpOnLobby"),Value=false,Callback=function(v)
    S.AutoTpOnLobby=v
end})

-- Main Render Loop
local fpsFrames,fpsAccum=0,0
Track(RS.RenderStepped:Connect(function(dt)
    if RT.Unloaded then return end

    UpdateKillAuraCircle()

    if IsAnyEspEnabled() then
        local cam=W.CurrentCamera
        local used=0
        if cam then
            local col=ESP_COLOR
            local thick=ESP_THICKNESS
            local vp=cam.ViewportSize
            local camPos=cam.CFrame.Position
            local maxDist=S.EspMaxDistance
            local origin=Vector2.new(vp.X*0.5,vp.Y)
            local fovHalfRad=math.rad(math.clamp(cam.FieldOfView,10,140))*0.5
            local twoTanHalfFov=2*math.tan(fovHalfRad)
            local minH=math.clamp(math.floor(vp.Y*ESP_MIN_H_RATIO+0.5),ESP_MIN_H_ABS,ESP_MAX_H_ABS)
            local minW=math.floor(minH*ESP_MIN_W_RATIO+0.5)
            local maxH=math.max(minH,math.floor(vp.Y*ESP_MAX_H_SCREEN))

            for _,pl in ipairs(P:GetPlayers()) do
                if pl~=LP then
                    local _,h,hrp=GetChar(pl)
                    if h and hrp and h.Health>0 then
                        local dist=(camPos-hrp.Position).Magnitude
                        if dist<=maxDist then
                            local centerSp=cam:WorldToViewportPoint(hrp.Position+ESP_CENTER_OFFSET)
                            local depth=centerSp.Z
                            if depth>0.5 then
                                local pxPerStud=vp.Y/math.max(0.5,depth*twoTanHalfFov)
                                local rawH=ESP_CHAR_HEIGHT*pxPerStud
                                local hPx=math.floor(math.clamp(rawH,minH,maxH)+0.5)
                                local wPx=math.max(minW,math.floor(hPx*ESP_BOX_RATIO+0.5))
                                local left=math.floor(centerSp.X-wPx*0.5+0.5)
                                local top=math.floor(centerSp.Y-hPx*0.5+0.5)
                                if left+wPx>-60 and left<vp.X+60 and top+hPx>-60 and top<vp.Y+60 then
                                    used=used+1
                                    local e=EspPool[used]
                                    if not e then
                                        e=CreateEspEntry()
                                        EspPool[used]=e
                                    end

                                    if S.EspBox then
                                        e.Root.Visible=true
                                        e.Root.Position=UDim2.fromOffset(left,top)
                                        e.Root.Size=UDim2.fromOffset(wPx,hPx)

                                        if S.EspFillBox then
                                            e.Fill.Visible=true
                                            e.Fill.BackgroundTransparency=FILL_TRANSPARENCY
                                            if S.ColoredEsp then
                                                local role=GetPlayerRole(pl)
                                                e.Fill.BackgroundColor3=RoleColors[role] or RoleColors.Innocent
                                            else
                                                e.Fill.BackgroundColor3=FILL_COLOR
                                            end
                                        else
                                            e.Fill.Visible=false
                                        end

                                        local minGapX=math.max(6,math.floor(wPx*0.40))
                                        local minGapY=math.max(8,math.floor(hPx*0.45))
                                        local maxCornerX=math.floor((wPx-minGapX)*0.5)
                                        local maxCornerY=math.floor((hPx-minGapY)*0.5)
                                        local cLen=math.floor(math.min(wPx*0.26,hPx*0.22)+0.5)
                                        cLen=math.clamp(cLen,ESP_MIN_CORNER_PX,math.max(ESP_MIN_CORNER_PX,math.min(maxCornerX,maxCornerY)))
                                        local cr=e.Corners
                                        cr[1].Position=UDim2.fromOffset(0,0) cr[1].Size=UDim2.fromOffset(cLen,thick)
                                        cr[2].Position=UDim2.fromOffset(0,0) cr[2].Size=UDim2.fromOffset(thick,cLen)
                                        cr[3].Position=UDim2.fromOffset(wPx-cLen,0) cr[3].Size=UDim2.fromOffset(cLen,thick)
                                        cr[4].Position=UDim2.fromOffset(wPx-thick,0) cr[4].Size=UDim2.fromOffset(thick,cLen)
                                        cr[5].Position=UDim2.fromOffset(0,hPx-thick) cr[5].Size=UDim2.fromOffset(cLen,thick)
                                        cr[6].Position=UDim2.fromOffset(0,hPx-cLen) cr[6].Size=UDim2.fromOffset(thick,cLen)
                                        cr[7].Position=UDim2.fromOffset(wPx-cLen,hPx-thick) cr[7].Size=UDim2.fromOffset(cLen,thick)
                                        cr[8].Position=UDim2.fromOffset(wPx-thick,hPx-cLen) cr[8].Size=UDim2.fromOffset(thick,cLen)
                                        for i=1,8 do
                                            cr[i].Visible=true
                                            cr[i].BackgroundColor3=col
                                        end

                                        if S.EspHealthBar then
                                            local hpPct=math.clamp(h.Health/math.max(1,h.MaxHealth),0,1)
                                            e.HpBg.Visible=true
                                            e.HpBg.Position=UDim2.fromOffset(-6,0)
                                            e.HpBg.Size=UDim2.fromOffset(3,hPx)
                                            e.HpFill.Size=UDim2.new(1,0,hpPct,0)
                                            e.HpFill.BackgroundColor3=Color3.fromHSV(hpPct*0.33,0.9,1)
                                        else
                                            e.HpBg.Visible=false
                                        end

                                        if S.EspName then
                                            e.NameLbl.Visible=true
                                            e.NameLbl.Position=UDim2.new(0.5,0,0,-3)
                                            e.NameLbl.TextColor3=col
                                            e.NameLbl.Text=pl.DisplayName
                                        else
                                            e.NameLbl.Visible=false
                                        end

                                        if S.EspDistance then
                                            e.DistLbl.Visible=true
                                            e.DistLbl.Position=UDim2.new(0.5,0,1,2)
                                            e.DistLbl.Text=string.format("%dM",math.floor(dist+0.5))
                                        else
                                            e.DistLbl.Visible=false
                                        end
                                    else
                                        e.Root.Visible=false
                                        e.Fill.Visible=false
                                        e.HpBg.Visible=false
                                        e.NameLbl.Visible=false
                                        e.DistLbl.Visible=false
                                        for i=1,8 do e.Corners[i].Visible=false end
                                    end

                                    if S.EspTracers then
                                        local p2=Vector2.new(left+wPx*0.5,top+hPx)
                                        local delta=p2-origin
                                        local mid=(origin+p2)*0.5
                                        e.Tracer.Visible=true
                                        e.Tracer.Position=UDim2.fromOffset(mid.X,mid.Y)
                                        e.Tracer.Size=UDim2.fromOffset(delta.Magnitude,thick)
                                        e.Tracer.Rotation=math.deg(math.atan2(delta.Y,delta.X))
                                        e.Tracer.BackgroundColor3=col
                                    else
                                        e.Tracer.Visible=false
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
        for i=used+1,#EspPool do
            EspPool[i].Root.Visible=false
            EspPool[i].Tracer.Visible=false
        end
    else
        HideAllEsp()
    end

    -- GunDrop ESP (Hero color + Line Gun Esp)
    if IsAnyGunEspEnabled() then
        local cam=W.CurrentCamera
        local gunPart=CachedGunPart
        if cam and gunPart and gunPart.Parent and gunPart:IsDescendantOf(W) and gunPart.Position.Y>-50 then
            local vp=cam.ViewportSize
            local camPos=cam.CFrame.Position
            local dist=(camPos-gunPart.Position).Magnitude
            local centerSp=cam:WorldToViewportPoint(gunPart.Position)
            local depth=centerSp.Z
            if depth>0.5 then
                local fovHalfRad=math.rad(math.clamp(cam.FieldOfView,10,140))*0.5
                local twoTanHalfFov=2*math.tan(fovHalfRad)
                local pxPerStud=vp.Y/math.max(0.5,depth*twoTanHalfFov)
                local rawH=2.1*pxPerStud
                local hPx=math.floor(math.clamp(rawH,20,math.floor(vp.Y*0.6))+0.5)
                local wPx=math.max(22,math.floor(hPx*1.15+0.5))
                local left=math.floor(centerSp.X-wPx*0.5+0.5)
                local top=math.floor(centerSp.Y-hPx*0.5+0.5)
                local onScreen=(left+wPx>-60 and left<vp.X+60 and top+hPx>-60 and top<vp.Y+60)

                if S.EspLineGun then
                    local origin=Vector2.new(vp.X*0.5,vp.Y)
                    local p2=Vector2.new(centerSp.X,centerSp.Y)
                    local delta=p2-origin
                    local mid=(origin+p2)*0.5
                    GunEsp.Tracer.Visible=true
                    GunEsp.Tracer.Position=UDim2.fromOffset(mid.X,mid.Y)
                    GunEsp.Tracer.Size=UDim2.fromOffset(delta.Magnitude,ESP_THICKNESS)
                    GunEsp.Tracer.Rotation=math.deg(math.atan2(delta.Y,delta.X))
                    GunEsp.Tracer.BackgroundColor3=GUN_ESP_COLOR
                else
                    GunEsp.Tracer.Visible=false
                end

                local showGunBox=onScreen and (S.EspGun or S.EspFillGun or S.EspDistanceGun or S.EspNameGun)
                if showGunBox then
                    GunEsp.Root.Visible=true
                    GunEsp.Root.Position=UDim2.fromOffset(left,top)
                    GunEsp.Root.Size=UDim2.fromOffset(wPx,hPx)

                    if S.EspFillGun then
                        GunEsp.Fill.Visible=true
                        GunEsp.Fill.BackgroundColor3=GUN_ESP_COLOR
                        GunEsp.Fill.BackgroundTransparency=FILL_TRANSPARENCY
                    else
                        GunEsp.Fill.Visible=false
                    end

                    if S.EspGun then
                        local thick=ESP_THICKNESS
                        local minGapX=math.max(5,math.floor(wPx*0.40))
                        local minGapY=math.max(5,math.floor(hPx*0.40))
                        local maxCornerX=math.floor((wPx-minGapX)*0.5)
                        local maxCornerY=math.floor((hPx-minGapY)*0.5)
                        local cLen=math.floor(math.min(wPx*0.26,hPx*0.26)+0.5)
                        cLen=math.clamp(cLen,4,math.max(4,math.min(maxCornerX,maxCornerY)))
                        local cr=GunEsp.Corners
                        cr[1].Position=UDim2.fromOffset(0,0) cr[1].Size=UDim2.fromOffset(cLen,thick)
                        cr[2].Position=UDim2.fromOffset(0,0) cr[2].Size=UDim2.fromOffset(thick,cLen)
                        cr[3].Position=UDim2.fromOffset(wPx-cLen,0) cr[3].Size=UDim2.fromOffset(cLen,thick)
                        cr[4].Position=UDim2.fromOffset(wPx-thick,0) cr[4].Size=UDim2.fromOffset(thick,cLen)
                        cr[5].Position=UDim2.fromOffset(0,hPx-thick) cr[5].Size=UDim2.fromOffset(cLen,thick)
                        cr[6].Position=UDim2.fromOffset(0,hPx-cLen) cr[6].Size=UDim2.fromOffset(thick,cLen)
                        cr[7].Position=UDim2.fromOffset(wPx-cLen,hPx-thick) cr[7].Size=UDim2.fromOffset(cLen,thick)
                        cr[8].Position=UDim2.fromOffset(wPx-thick,hPx-cLen) cr[8].Size=UDim2.fromOffset(thick,cLen)
                        for i=1,8 do
                            cr[i].Visible=true
                            cr[i].BackgroundColor3=GUN_ESP_COLOR
                        end
                    else
                        for i=1,8 do GunEsp.Corners[i].Visible=false end
                    end

                    if S.EspNameGun then
                        GunEsp.NameLbl.Visible=true
                        GunEsp.NameLbl.Position=UDim2.new(0.5,0,0,-3)
                        GunEsp.NameLbl.TextColor3=GUN_ESP_COLOR
                        GunEsp.NameLbl.Text="Gun"
                    else
                        GunEsp.NameLbl.Visible=false
                    end

                    if S.EspDistanceGun then
                        GunEsp.DistLbl.Visible=true
                        GunEsp.DistLbl.Position=UDim2.new(0.5,0,1,2)
                        GunEsp.DistLbl.Text=string.format("%dM",math.floor(dist+0.5))
                    else
                        GunEsp.DistLbl.Visible=false
                    end
                else
                    GunEsp.Root.Visible=false
                end
            else
                HideGunEsp()
            end
        else
            HideGunEsp()
        end
    else
        HideGunEsp()
    end

    if S.AutoFarm and not KillingAll and not GrabbingGun and not Flinging then
        local pauseForLobby=(FarmState.BagHandled and S.AutoTpOnLobby)
        local c,h,hrp=GetChar()
        if not pauseForLobby and c and h and hrp and h.Health>0 then
            local coin=GetNearestCachedCoin(hrp.Position)
            if coin then
                FarmState.WasFarming=true
                if FarmState.SavedAutoRotate==nil then FarmState.SavedAutoRotate=h.AutoRotate end
                h.AutoRotate=false
                h.PlatformStand=true
                if not FarmState.BV or FarmState.BV.Parent~=hrp then
                    if FarmState.BV then pcall(function() FarmState.BV:Destroy() end) end
                    FarmState.BV=Instance.new("BodyVelocity")
                    FarmState.BV.Name="Unverse_FarmBV"
                    FarmState.BV.MaxForce=Vector3.new(math.huge,math.huge,math.huge)
                    FarmState.BV.Velocity=Vector3.zero
                    FarmState.BV.Parent=hrp
                end
                if not FarmState.BG or FarmState.BG.Parent~=hrp then
                    if FarmState.BG then pcall(function() FarmState.BG:Destroy() end) end
                    FarmState.BG=Instance.new("BodyGyro")
                    FarmState.BG.Name="Unverse_FarmBG"
                    FarmState.BG.MaxTorque=Vector3.new(math.huge,math.huge,math.huge)
                    FarmState.BG.P=1e6
                    FarmState.BG.D=1e4
                    FarmState.BG.CFrame=hrp.CFrame
                    FarmState.BG.Parent=hrp
                end

                hrp.AssemblyLinearVelocity=Vector3.zero
                hrp.AssemblyAngularVelocity=Vector3.zero

                local coinPos=coin.Position
                local isHidden=(S.AutoFarmStyle=="Hidden")
                if isHidden then
                    FarmState.WasHidden=true
                    FarmState.LastSafeSurfacePos=coinPos
                elseif FarmState.WasHidden then
                    LiftFromHidden()
                end
                local targetY=isHidden and math.max(BaseDestroyHeight+55,coinPos.Y-6.2) or coinPos.Y
                local flyTarget=Vector3.new(coinPos.X,targetY,coinPos.Z)
                local delta=flyTarget-hrp.Position
                local dist=delta.Magnitude
                local flatDelta=Vector3.new(coinPos.X-hrp.Position.X,0,coinPos.Z-hrp.Position.Z)
                if flatDelta.Magnitude>0.35 then
                    FarmState.Yaw=math.atan2(-flatDelta.X,-flatDelta.Z)
                end

                local farmSpd=math.clamp(tonumber(S.AutoFarmSpeed) or 23.7,12,24)
                local step=math.min(dist,farmSpd*math.clamp(dt or 0.016,0,0.05))
                local nextPos=dist>0.05 and (hrp.Position+delta.Unit*step) or flyTarget
                local rotCF
                if S.AutoFarmMode=="On Back" then
                    rotCF=CFrame.new(nextPos)*CFrame.Angles(0,FarmState.Yaw,0)*CFrame.Angles(math.rad(90),0,0)
                else
                    rotCF=CFrame.new(nextPos)*CFrame.Angles(0,FarmState.Yaw,0)
                end

                FarmState.BG.CFrame=rotCF
                hrp.CFrame=rotCF

                local collectDist=isHidden and flatDelta.Magnitude or (coinPos-hrp.Position).Magnitude
                local maxCollectDist=isHidden and 2.8 or 2.6
                local verticalOk=(not isHidden) or (math.abs(hrp.Position.Y-targetY)<=2.2)
                if collectDist<=maxCollectDist and verticalOk then
                    if not FarmState.Counted[coin] then
                        FarmState.Counted[coin]=true
                        FarmState.Collected+=1
                    end
                    if type(firetouchinterest)=="function" then
                        pcall(function()
                            firetouchinterest(hrp,coin,0)
                            firetouchinterest(hrp,coin,1)
                        end)
                    end
                    if not FarmState.CoinArrive then
                        FarmState.CoinArrive=tick()
                    elseif (tick()-FarmState.CoinArrive)>=0.12 then
                        FarmState.Visited[coin]=tick()+3
                        FarmState.CurrentCoin=nil
                        FarmState.CoinArrive=nil
                    end
                end
            elseif FarmState.WasFarming then
                StopAutoFarm()
            end
        elseif FarmState.WasFarming then
            StopAutoFarm()
        end
    elseif S.Fly and not KillingAll and not GrabbingGun and not Flinging then
        StopFarmBody()
        local c,h,hrp=GetChar()
        local cam=W.CurrentCamera
        if c and h and hrp and h.Health>0 and cam then
            if not FlyState.Active or not FlyState.BV or not FlyState.BV.Parent or not FlyState.BG or not FlyState.BG.Parent then
                StartFly()
            end
            h.PlatformStand=true
            local flySpd=S.FlySpeed
            local md=h.MoveDirection
            local moveVec=Vector3.zero
            if md.Magnitude>0.05 then
                local flatLook=Vector3.new(cam.CFrame.LookVector.X,0,cam.CFrame.LookVector.Z)
                local flatRight=Vector3.new(cam.CFrame.RightVector.X,0,cam.CFrame.RightVector.Z)
                if flatLook.Magnitude>0.01 and flatRight.Magnitude>0.01 then
                    local fwd=md:Dot(flatLook.Unit)
                    local rgt=md:Dot(flatRight.Unit)
                    moveVec=(cam.CFrame.LookVector*fwd)+(cam.CFrame.RightVector*rgt)
                else
                    moveVec=md
                end
            end
            if UIS:IsKeyDown(Enum.KeyCode.Space) or UIS:IsKeyDown(Enum.KeyCode.E) then
                moveVec=moveVec+Vector3.new(0,1,0)
            end
            if UIS:IsKeyDown(Enum.KeyCode.LeftShift) or UIS:IsKeyDown(Enum.KeyCode.Q) then
                moveVec=moveVec-Vector3.new(0,1,0)
            end
            if FlyState.BG then FlyState.BG.CFrame=cam.CFrame end
            if FlyState.BV then
                FlyState.BV.Velocity=(moveVec.Magnitude>0.01 and moveVec.Unit or Vector3.zero)*flySpd
            end
        elseif FlyState.Active then
            StopFly()
        end
    else
        if FlyState.Active and not Flinging then StopFly() end
        if FarmState.WasFarming and not KillingAll and not GrabbingGun and not Flinging then StopAutoFarm() end
    end

    fpsFrames=fpsFrames+1
    fpsAccum=fpsAccum+dt
    if fpsAccum>=0.45 then
        InfoState.Fps=math.max(1,math.floor((fpsFrames/fpsAccum)+0.5))
        fpsFrames,fpsAccum=0,0
        local ping=0
        pcall(function() ping=math.floor(St.Network.ServerStatsItem["Data Ping"]:GetValue()+0.5) end)
        if ping<=0 then pcall(function() ping=math.floor(LP:GetNetworkPing()*1000+0.5) end) end
        InfoState.Ping=math.max(ping,0)
        UpdateMainInfo()
    end
end))

local LastHbTick,LastAutoJump,LastOverlayTick,LastInvisTransTick=0,0,0,0
Track(RS.Heartbeat:Connect(function()
    if RT.Unloaded then return end
    local now=tick()
    if (now-LastOverlayTick)>=0.06 then
        LastOverlayTick=now
        if S.KillAllBtn or S.AutoFarmBtn or S.GrabGunBtn then
            SyncOverlayButtons()
        end
    end

    -- Auto Kill All & Auto Tp On Lobby after bag is full
    if S.AutoFarm and (S.AutoKillAll or S.AutoTpOnLobby) and not KillingAll and not GrabbingGun and not Flinging and (now-FarmState.LastBagCheck)>=0.25 then
        FarmState.LastBagCheck=now
        local prevContainer=FarmState.Container
        local curContainer=W:FindFirstChild("CoinContainer",true)
        if curContainer~=prevContainer then
            FarmState.Container=curContainer
            if not curContainer then
                ResetFarmRoundState()
            end
        end
        if not FarmState.BagHandled and IsBagFull() then
            FarmState.BagHandled=true
            task.spawn(function()
                if S.AutoKillAll and FindKnife() and not RT.Unloaded then
                    RunKillAll("Remote Events")
                    local waitT=tick()
                    while KillingAll and (tick()-waitT)<5 and not RT.Unloaded do
                        RS.Heartbeat:Wait()
                    end
                end
                if S.AutoTpOnLobby and not RT.Unloaded then
                    StopAutoFarm(true)
                    TeleportToLobby()
                end
            end)
        end
    end

    -- Kill Aura attack check
    if S.KillAura and not KillingAll and not GrabbingGun and not Flinging and (now-LastKillAuraTick)>=0.14 then
        local c,h,hrp=GetChar()
        if c and h and hrp and h.Health>0 then
            local knife=FindKnife()
            if knife then
                local radius=S.KillAuraRadius
                local targets={}
                for _,pl in ipairs(P:GetPlayers()) do
                    if pl~=LP then
                        local tc,th,thrp=GetChar(pl)
                        if tc and th and thrp and th.Health>0 and thrp.Position.Y>-50 then
                            if (thrp.Position-hrp.Position).Magnitude<=radius then
                                table.insert(targets,thrp)
                            end
                        end
                    end
                end
                if #targets>0 then
                    LastKillAuraTick=now
                    if knife.Parent~=c then
                        pcall(function() h:EquipTool(knife) end)
                    end
                    local handle=knife:FindFirstChild("Handle") or knife:FindFirstChildWhichIsA("BasePart") or hrp
                    for _,thrp in ipairs(targets) do
                        FireKnifeRemotesBring(knife,thrp,handle,true)
                    end
                end
            end
        end
    end

    local c,h,hrp=GetChar()
    if h and hrp and h.Health>0 and not Flinging then
        -- Anti Fling local velocity clamp (Shitaro / Infinite Yield style)
        if S.AntiFling and not KillingAll and not GrabbingGun and not S.Fly and not S.AutoFarm and not S.TouchFling and not S.Invisible then
            local lv=hrp.AssemblyLinearVelocity.Magnitude
            local av=hrp.AssemblyAngularVelocity.Magnitude
            if lv>110 or av>110 then
                for _,pt in ipairs(c:GetChildren()) do
                    if pt:IsA("BasePart") then
                        pt.Velocity=Vector3.zero
                        pt.RotVelocity=Vector3.zero
                        pt.AssemblyLinearVelocity=Vector3.zero
                        pt.AssemblyAngularVelocity=Vector3.zero
                    end
                end
                if AntiFlingState.LastSafeCF then
                    pcall(function() hrp.CFrame=CFrame.new(AntiFlingState.LastSafeCF.Position)*hrp.CFrame.Rotation end)
                end
            elseif lv<60 and av<60 and hrp.Position.Y>(BaseDestroyHeight+35) then
                AntiFlingState.LastSafeCF=hrp.CFrame
            end
        end

        if S.WalkSpeed~=16 and h.WalkSpeed~=S.WalkSpeed then
            h.WalkSpeed=S.WalkSpeed
        end
        if S.JumpPower~=50 then
            h.UseJumpPower=true
            if h.JumpPower~=S.JumpPower then h.JumpPower=S.JumpPower end
        end
        if S.AutoJump and not S.Fly and not S.AutoFarm and not GrabbingGun and (now-LastAutoJump)>=0.12 then
            local st=h:GetState()
            local grounded=(h.FloorMaterial~=Enum.Material.Air) or (st==Enum.HumanoidStateType.Running) or (st==Enum.HumanoidStateType.RunningNoPhysics) or (st==Enum.HumanoidStateType.Landed)
            if grounded then
                LastAutoJump=now
                TriggerJump(h,hrp)
            end
        end
    end

    if (now-LastHbTick)>=0.25 then
        LastHbTick=now
        if S.Skybox then
            local d=Skies[S.SkyStyle] or Skies["Cloudy Horizon"]
            L.ClockTime,L.FogEnd=d[7],100000
        end
        if (S.EspBox and S.EspName) or next(SavedNameProps) then
            SyncDefaultNames()
        end
    end

    if S.Invisible and (now-LastInvisTransTick)>=0.2 then
        LastInvisTransTick=now
        ApplyInvisTransparency(c,true)
    end

    -- Подмена хитбокса под картой в самом конце Heartbeat (до репликации), восстановление в First RenderStep
    if S.Invisible then
        ApplyInvisUnderMap()
    elseif InvisState.Swapped then
        RestoreInvisFrame()
    end
end))

local function ApplyComments(show)
    S.ShowComments=show
    local dTbl=DescText[S.Language] or DescText["English"]
    for _,r in ipairs({GuiRoot(),CG,LP:FindFirstChild("PlayerGui")}) do
        if r then
            local okDesc,descs=pcall(function() return r:GetDescendants() end)
            if okDesc and descs then
                for _,lbl in ipairs(descs) do
                    if lbl:IsA("TextLabel") then
                        local key=lbl:GetAttribute("UV_Key") or ReverseKey[lbl.Text]
                        if key and dTbl[key] then
                            lbl:SetAttribute("UV_Key",key)
                            local holder=lbl.Parent
                            if holder and holder:IsA("GuiObject") then
                                local custom=holder:FindFirstChild("UV_CustomComment")
                                if show then
                                    if not custom then
                                        custom=Instance.new("TextLabel",holder)
                                        custom.Name,custom.BackgroundTransparency,custom.AutomaticSize="UV_CustomComment",1,Enum.AutomaticSize.Y
                                        custom.Size,custom.Position=UDim2.new(1,0,0,0),UDim2.fromOffset(0,lbl.AbsoluteSize.Y>0 and (lbl.AbsoluteSize.Y+2) or 19)
                                        custom.Font,custom.TextSize,custom.TextColor3=Enum.Font.Gotham,11,Color3.fromRGB(165,165,175)
                                        custom.TextXAlignment,custom.TextWrapped,custom.LayoutOrder=Enum.TextXAlignment.Left,true,lbl.LayoutOrder+1
                                    end
                                    custom.Text,custom.Visible=dTbl[key],true
                                elseif custom then custom:Destroy() end
                            end
                        end
                    end
                end
            end
        end
    end
end

local function ApplyLanguage(lang)
    if not LangText[lang] then lang="English" end
    S.Language=lang
    for k,tab in pairs(Tabs) do
        pcall(function() if tab.SetTitle then tab:SetTitle(Tr(k)) end end)
    end
    for k,el in pairs(UI) do
        if LangText[lang][k] then
            pcall(function() if el.SetTitle then el:SetTitle(Tr(k)) end end)
        end
    end
    for _,r in ipairs({GuiRoot(),CG,LP:FindFirstChild("PlayerGui")}) do
        if r then
            local okDesc,descs=pcall(function() return r:GetDescendants() end)
            if okDesc and descs then
                for _,lbl in ipairs(descs) do
                    if lbl:IsA("TextLabel") then
                        local key=lbl:GetAttribute("UV_Key") or ReverseKey[lbl.Text]
                        if key and LangText[lang][key] then
                            lbl:SetAttribute("UV_Key",key)
                            lbl.Text=Tr(key)
                        end
                    end
                end
            end
        end
    end
    UpdateMainInfo()
    ApplyComments(S.ShowComments)
end

local function WaitForMenuGui(timeout)
    local t0=tick()
    while not RT.Unloaded and (tick()-t0)<(timeout or 1.5) do
        local sg,frame=FindWindUIMainFrame()
        if sg and frame then
            CachedMenuGui,CachedMenuFrame=sg,frame
            if sg.DisplayOrder<50 then sg.DisplayOrder=50 end
            return true
        end
        task.wait(0.05)
    end
    return false
end

local function UnloadScript()
    if RT.Unloaded then return end
    RT.Unloaded=true
    KillingAll=false
    GrabbingGun=false
    Flinging=false
    S.Skybox,S.Fly,S.Noclip,S.AirJump,S.AutoJump,S.AutoFarm,S.AutoKillAll,S.AutoTpOnLobby=false,false,false,false,false,false,false,false
    S.KillAllBtn,S.AutoFarmBtn,S.GrabGunBtn=false,false,false
    S.KillAura,S.ShowKillAuraRadius,S.TouchFling,S.KlickFling,S.AntiFling,S.Invisible=false,false,false,false,false,false
    S.EspBox,S.EspFillBox,S.EspName,S.EspDistance,S.EspHealthBar,S.EspTracers=false,false,false,false,false,false
    S.EspGun,S.EspFillGun,S.EspDistanceGun,S.EspNameGun,S.EspLineGun=false,false,false,false,false
    pcall(function() RS:UnbindFromRenderStep("Unverse_InvisRestore") end)
    RestoreInvisFrame()
    ApplyInvisTransparency(LP.Character,false)
    RestoreAntiFling()
    DestroyKillAuraCircle()
    RestoreCollisions()
    SyncDefaultNames()
    StopFly()
    StopAutoFarm()
    HideAllEsp()
    HideGunEsp()
    SyncVoidProtection()
    if Loader and Loader.Destroy then Loader.Destroy() end
    if EspGui then pcall(function() EspGui:Destroy() end) end
    if KillAllOverlay and KillAllOverlay.Gui then pcall(function() KillAllOverlay.Gui:Destroy() end) end
    if AutoFarmOverlay and AutoFarmOverlay.Gui then pcall(function() AutoFarmOverlay.Gui:Destroy() end) end
    if GrabGunOverlay and GrabGunOverlay.Gui then pcall(function() GrabGunOverlay.Gui:Destroy() end) end
    local _,h=GetChar()
    if h then
        h.WalkSpeed,h.JumpPower=16,50
        pcall(function() h:SetStateEnabled(Enum.HumanoidStateType.Seated,true) end)
        if W.CurrentCamera then pcall(function() W.CurrentCamera.CameraSubject=h end) end
    end
    for _,c in ipairs(RT.Conns) do pcall(function() c:Disconnect() end) end
    table.clear(RT.Conns)
    UpdateSky()
    pcall(function() if Window and Window.Destroy then Window:Destroy() end end)
end

Loader.Set(90,"Applying settings",95)

UI.ShowMessages=Tabs.Settings:Toggle({Title=Tr("ShowMessages"),Value=false,Callback=function(v) S.ShowMessages=v end})
UI.ShowComments=Tabs.Settings:Toggle({Title=Tr("ShowComments"),Value=false,Callback=function(v) ApplyComments(v) end})
UI.Language=Tabs.Settings:Dropdown({Title=Tr("Language"),Values={"English","Русский","العربية"},Value="English",Multi=false,AllowNone=false,Callback=function(v) ApplyLanguage(v) end})
UI.MenuColor=Tabs.Settings:Colorpicker({Title=Tr("MenuColor"),Default=S.MenuColor,Callback=function(v) ApplyMenuColor(v) end})

local Cfg={Dir="Unverse_Configs",Mem={},Name="default",Sel="default"}
local function EnsureCfgDir() pcall(function() if isfolder and makefolder and not isfolder(Cfg.Dir) then makefolder(Cfg.Dir) end end) end
EnsureCfgDir()

local function GetCfgList()
    local list,seen={},{}
    EnsureCfgDir()
    pcall(function() if listfiles then for _,f in ipairs(listfiles(Cfg.Dir)) do local n=f:match("([^/\\]+)%.json$") if n and not seen[n] then seen[n]=true table.insert(list,n) end end end end)
    for n,_ in pairs(Cfg.Mem) do if not seen[n] then seen[n]=true table.insert(list,n) end end
    if #list==0 then table.insert(list,"default") end
    return list
end

local function SetElem(el,val)
    if not el then return end
    pcall(function() if el.Set then el:Set(val) end end)
    pcall(function() if el.Select then el:Select(val) end end)
end

local function SaveCfg(name)
    name=(name and name:gsub("[^%w_%-%s]","")) or "default"
    if name=="" then name="default" end
    local dump={}
    for k,v in pairs(S) do
        if typeof(v)=="Color3" then
            dump[k]={__c3=true,r=math.floor(v.R*255+0.5),g=math.floor(v.G*255+0.5),b=math.floor(v.B*255+0.5)}
        else
            dump[k]=v
        end
    end
    local ok,enc=pcall(function() return HS:JSONEncode(dump) end)
    if not ok then return end
    Cfg.Mem[name]=enc
    EnsureCfgDir()
    pcall(function() if writefile then writefile(Cfg.Dir.."/"..name..".json",enc) end end)
    Cfg.Sel=name
    local lst=GetCfgList()
    pcall(function() if UI.CfgSelect and UI.CfgSelect.Refresh then UI.CfgSelect:Refresh(lst) end end)
    SetElem(UI.CfgSelect,name)
    Notify(Tr("N_Saved")..name,2.5)
end

local function LoadCfg(name)
    local raw=Cfg.Mem[name]
    pcall(function() local p=Cfg.Dir.."/"..name..".json" if isfile and readfile and isfile(p) then raw=readfile(p) end end)
    if not raw then Notify(Tr("N_NotFound"),2.5) return end
    local ok,data=pcall(function() return HS:JSONDecode(raw) end)
    if not ok or type(data)~="table" then return end
    for k,v in pairs(data) do
        if S[k]~=nil then
            if type(v)=="table" and v.__c3 then
                S[k]=Color3.fromRGB(v.r or 5,v.g or 5,v.b or 5)
            elseif typeof(S[k])~="Color3" then
                S[k]=v
            end
        end
    end
    if not Skies[S.SkyStyle] then S.SkyStyle="Cloudy Horizon" end
    if not LangText[S.Language] then S.Language="English" end
    if S.AutoFarmMode~="On Back" and S.AutoFarmMode~="Standing" then S.AutoFarmMode="On Back" end
    if S.AutoFarmStyle~="Ordinary" and S.AutoFarmStyle~="Hidden" then S.AutoFarmStyle="Ordinary" end
    if S.KillAllType~="Remote Events" and S.KillAllType~="Teleport" and S.KillAllType~="Bring" then S.KillAllType="Remote Events" end
    S.WalkSpeed=math.clamp(tonumber(S.WalkSpeed) or 16,10,100)
    S.JumpPower=math.clamp(tonumber(S.JumpPower) or 50,40,200)
    S.FlySpeed=math.clamp(tonumber(S.FlySpeed) or 50,15,150)
    S.AutoFarmSpeed=math.clamp(tonumber(S.AutoFarmSpeed) or 23.7,12,24)
    S.KillAuraRadius=math.clamp(tonumber(S.KillAuraRadius) or 15,5,60)
    S.EspMaxDistance=math.clamp(tonumber(S.EspMaxDistance) or 1000,50,2000)
    FarmState.Syncing=true
    for k,el in pairs(UI) do if S[k]~=nil then SetElem(el,S[k]) end end
    FarmState.Syncing=false
    ApplyMenuColor(S.MenuColor)
    UpdateSky()
    UpdateKillAuraCircle()
    SyncOverlayButtons()
    SyncVoidProtection()
    if not S.AntiFling then RestoreAntiFling() end
    if S.Invisible then
        ApplyInvisTransparency(LP.Character,true)
    else
        RestoreInvisFrame()
        ApplyInvisTransparency(LP.Character,false)
    end
    if IsAnyGunEspEnabled() then RefreshGunDrop() else HideGunEsp() end
    if not IsAnyEspEnabled() then HideAllEsp() end
    if not S.Noclip and not S.AutoFarm then RestoreCollisions() end
    SyncDefaultNames()
    if S.Fly then StartFly() else StopFly() end
    if not S.AutoFarm then StopAutoFarm() end
    ApplyLanguage(S.Language)
    Notify(Tr("N_Loaded")..name,2.5)
end

local function DeleteCfg(name)
    Cfg.Mem[name]=nil
    pcall(function() local p=Cfg.Dir.."/"..name..".json" if isfile and delfile and isfile(p) then delfile(p) end end)
    local lst=GetCfgList()
    Cfg.Sel=lst[1] or "default"
    pcall(function() if UI.CfgSelect and UI.CfgSelect.Refresh then UI.CfgSelect:Refresh(lst) end end)
    SetElem(UI.CfgSelect,Cfg.Sel)
    Notify(Tr("N_Deleted")..name,2.5)
end

UI.CfgName=Tabs.Settings:Input({Title=Tr("CfgName"),Value="default",Placeholder=Tr("CfgPlaceholder"),Callback=function(v) if v and v~="" then Cfg.Name=v end end})
UI.CfgSelect=Tabs.Settings:Dropdown({Title=Tr("CfgSelect"),Values=GetCfgList(),Value="default",Multi=false,AllowNone=false,Callback=function(v) Cfg.Sel=v end})
UI.CfgSave=Tabs.Settings:Button({Title=Tr("CfgSave"),Callback=function() SaveCfg(Cfg.Name) end})
UI.CfgLoad=Tabs.Settings:Button({Title=Tr("CfgLoad"),Callback=function() LoadCfg(Cfg.Sel) end})
UI.CfgDelete=Tabs.Settings:Button({Title=Tr("CfgDelete"),Callback=function() DeleteCfg(Cfg.Sel) end})
UI.Unload=Tabs.Settings:Button({Title=Tr("Unload"),Callback=UnloadScript})
UI.Leave=Tabs.Settings:Button({Title=Tr("Leave"),Callback=function() pcall(function() LP:Kick("Unverse Leave") end) task.wait(0.1) pcall(function() game:Shutdown() end) end})
UI.Rejoin=Tabs.Settings:Button({Title=Tr("Rejoin"),Callback=function() if #P:GetPlayers()<=1 then TS:Teleport(game.PlaceId,LP) else TS:TeleportToPlaceInstance(game.PlaceId,game.JobId,LP) end end})
UI.Respawn=Tabs.Settings:Button({Title=Tr("Respawn"),Callback=function() local _,h=GetChar() if h then h.Health=0 end end})

task.spawn(function()
    WaitForMenuGui(1.5)
    pcall(ApplyLanguage,S.Language)
    pcall(SyncOverlayButtons)
    pcall(function() Loader.Finish() end)
    Notify(Tr("N_LoadedHub"),2.5)
end)
end,function(err)
    if Loader and Loader.Destroy then Loader.Destroy() end
    NotifySys("Unverse Error: "..tostring(err))
    warn("[Unverse Error]",err)
end)
