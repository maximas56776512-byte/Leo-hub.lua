-- Services
local Players = game:GetService("Players")
local RS = game:GetService("RunService")
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- GUI principal
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "LeoHubUI"
ScreenGui.Parent = LP:WaitForChild("PlayerGui")

local Main = Instance.new("Frame")
Main.Parent = ScreenGui
Main.Size = UDim2.new(0, 400, 0, 400)
Main.Position = UDim2.new(0.5, -200, 0.5, -200)
Main.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
Main.BorderSizePixel = 0

local Title = Instance.new("TextLabel")
Title.Parent = Main
Title.Size = UDim2.new(1, 0, 0, 40)
Title.Position = UDim2.new(0,0,0,0)
Title.BackgroundColor3 = Color3.fromRGB(35,35,35)
Title.Text = "LEO HUB"
Title.TextColor3 = Color3.new(1,1,1)
Title.TextSize = 22

local Container = Instance.new("Frame")
Container.Parent = Main
Container.Size = UDim2.new(1,0,1,-40)
Container.Position = UDim2.new(0,0,0,40)
Container.BackgroundTransparency = 1

local UIList = Instance.new("UIListLayout")
UIList.Parent = Container
UIList.Padding = UDim.new(0,10)

-- Variáveis de estado
local speedOn, sp_val = false, 100
local jumpOn, hj_pow = false, 100
local visualOn = false
local fov_on, fov_rad = false, 100
local nearest = nil

-- Pega humanoid e rootpart
local Humanoid, RootPart
local function getchar()
    local c = LP.Character or LP.CharacterAdded:Wait()
    Humanoid = c:WaitForChild("Humanoid")
    RootPart = c:WaitForChild("HumanoidRootPart")
end
getchar()
LP.CharacterAdded:Connect(getchar)

-- Função para criar toggle
local function CreateToggle(text, callback)
    local Button = Instance.new("TextButton")
    Button.Parent = Container
    Button.Size = UDim2.new(0.9, 0, 0, 40)
    Button.Position = UDim2.new(0.05,0,0,0)
    Button.BackgroundColor3 = Color3.fromRGB(45,45,45)
    Button.TextColor3 = Color3.new(1,1,1)
    Button.TextSize = 18

    local state = false
    Button.Text = text .. " [OFF]"

    Button.MouseButton1Click:Connect(function()
        state = not state
        Button.Text = text .. (state and " [ON]" or " [OFF]")
        if callback then callback(state) end
    end)

    return Button
end

-- Função para criar slider
local function CreateSlider(text, min, max, default, callback)
    local Frame = Instance.new("Frame")
    Frame.Parent = Container
    Frame.Size = UDim2.new(0.9,0,0,40)
    Frame.BackgroundColor3 = Color3.fromRGB(45,45,45)

    local Label = Instance.new("TextLabel")
    Label.Parent = Frame
    Label.Size = UDim2.new(1,0,0.5,0)
    Label.Text = text .. ": " .. default
    Label.TextColor3 = Color3.new(1,1,1)
    Label.BackgroundTransparency = 1
    Label.TextSize = 16

    local Slider = Instance.new("TextBox")
    Slider.Parent = Frame
    Slider.Size = UDim2.new(0.9,0,0.5,0)
    Slider.Position = UDim2.new(0.05,0,0.5,0)
    Slider.Text = tostring(default)
    Slider.ClearTextOnFocus = false
    Slider.TextColor3 = Color3.new(1,1,1)
    Slider.BackgroundColor3 = Color3.fromRGB(35,35,35)

    Slider.FocusLost:Connect(function()
        local val = tonumber(Slider.Text)
        if val then
            val = math.clamp(val, min, max)
            Slider.Text = tostring(val)
            Label.Text = text .. ": " .. val
            if callback then callback(val) end
        else
            Slider.Text = tostring(default)
        end
    end)
end

-- Toggles
CreateToggle("Super Speed", function(s) speedOn = s end)
CreateToggle("High Jump", function(s) jumpOn = s end)
CreateToggle("Visual Players", function(s) visualOn = s end)
CreateToggle("Aimbot FOV", function(s) fov_on = s end)
CreateToggle("Destroy UI", function() ScreenGui:Destroy() end)

-- Sliders
CreateSlider("Speed Power",16,200,100,function(v) sp_val=v end)
CreateSlider("Jump Power",50,200,100,function(v) hj_pow=v end)
CreateSlider("FOV Range",10,300,100,function(v) fov_rad=v end)

-- Função para calcular ângulo
local function angle(v1,v2)
    return math.deg(math.acos(math.clamp(v1:Dot(v2)/(v1.Magnitude*v2.Magnitude),-1,1)))
end

-- RenderStepped
RS.RenderStepped:Connect(function()
    -- Super Speed
    if speedOn and Humanoid and RootPart then
        local look = RootPart.CFrame.LookVector
        local vel = Vector3.new(look.X,0,look.Z).Unit * sp_val
        RootPart.Velocity = Vector3.new(vel.X, RootPart.Velocity.Y, vel.Z)
    end

    -- High Jump
    if Humanoid then
        Humanoid.JumpPower = jumpOn and hj_pow or 50
    end

    -- Visual ESP
    for _,p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local head = p.Character:FindFirstChild("Head")
            if head then
                if visualOn then
                    if not head:FindFirstChild("ESPHighlight") then
                        local h = Instance.new("Highlight")
                        h.Name = "ESPHighlight"
                        h.Parent = head
                        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                        h.FillColor = Color3.new(1,0,0)
                        h.OutlineColor = Color3.new(1,1,1)
                    end
                else
                    local h = head:FindFirstChild("ESPHighlight")
                    if h then h:Destroy() end
                end
            end
        end
    end

    -- Aimbot FOV
    if fov_on and LP.Character and Humanoid and RootPart then
        local myhead = LP.Character:FindFirstChild("Head")
        if myhead then
            local campos = Camera.CFrame.Position
            local camlook = Camera.CFrame.LookVector
            nearest = nil
            local best = math.huge
            for _,p in ipairs(Players:GetPlayers()) do
                if p ~= LP and p.Character then
                    local head = p.Character:FindFirstChild("Head")
                    if head then
                        local rel = (head.Position - campos).Unit
                        local ang = angle(camlook, rel)
                        if ang <= fov_rad and ang < best then
                            best = ang
                            nearest = head
                        end
                    end
                end
            end
            if nearest then
                Camera.CFrame = CFrame.new(campos, nearest.Position)
            end
        end
    end
end)
