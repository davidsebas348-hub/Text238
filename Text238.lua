if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer

-- ===== CONFIG =====
local SMOOTHNESS = 0.2      -- 0 = instantáneo, 1 = muy lento
local MAX_DISTANCE = 500     -- rango máximo para detectar objetivo

-- ===== TOGGLE =====
if _G.CHAR_FOCUS_CONN then
    _G.CHAR_FOCUS_CONN:Disconnect()
    _G.CHAR_FOCUS_CONN = nil
    return
end

-- ===== FUNCIONES =====
local function getCharacter()
    return LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
end

local function getClosestTarget(character)
    local closest = nil
    local shortestDistance = math.huge
    local myRoot = character:FindFirstChild("HumanoidRootPart")
    if not myRoot then return nil end

    -- Buscar jugadores vivos
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            if hrp and hum and hum.Health > 0 then
                local dist = (hrp.Position - myRoot.Position).Magnitude
                if dist < shortestDistance and dist <= MAX_DISTANCE then
                    shortestDistance = dist
                    closest = hrp
                end
            end
        end
    end

    -- Buscar NPCs vivos
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and obj ~= character then
            local hrp = obj:FindFirstChild("HumanoidRootPart")
            local hum = obj:FindFirstChildOfClass("Humanoid")
            if hrp and hum and hum.Health > 0 then
                local dist = (hrp.Position - myRoot.Position).Magnitude
                if dist < shortestDistance and dist <= MAX_DISTANCE then
                    shortestDistance = dist
                    closest = hrp
                end
            end
        end
    end

    return closest
end

-- ===== LOOP PRINCIPAL =====
_G.CHAR_FOCUS_CONN = RunService.RenderStepped:Connect(function()
    local character = getCharacter()
    local myRoot = character:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end

    local target = getClosestTarget(character)
    if target then
        -- Forzar rotación del personaje aunque Shift Lock esté activo
        local hum = character:FindFirstChildOfClass("Humanoid")
        if hum then hum.AutoRotate = false end

        local targetPos = Vector3.new(target.Position.X, myRoot.Position.Y, target.Position.Z)
        myRoot.CFrame = myRoot.CFrame:Lerp(
            CFrame.new(myRoot.Position, targetPos),
            SMOOTHNESS
        )
    end
end)
