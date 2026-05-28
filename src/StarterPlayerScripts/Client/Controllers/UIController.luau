-- HUD da arma: contador de munição (lê o State) e hitmarker (ouve o servidor).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local State = require(ReplicatedStorage.Shared.Framework.State)
local Net = require(ReplicatedStorage.Shared.Net.Net)

local player = Players.LocalPlayer

local UIController = {}

function UIController:init()
	self._ammoLabel = nil :: TextLabel?
	self._hitmarker = nil :: TextLabel?
end

function UIController:start()
	local gui = Instance.new("ScreenGui")
	gui.Name = "WeaponHUD"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.Parent = player:WaitForChild("PlayerGui")

	local ammo = Instance.new("TextLabel")
	ammo.Name = "Ammo"
	ammo.AnchorPoint = Vector2.new(1, 1)
	ammo.Position = UDim2.new(1, -24, 1, -24)
	ammo.Size = UDim2.fromOffset(220, 60)
	ammo.BackgroundTransparency = 1
	ammo.Font = Enum.Font.GothamBold
	ammo.TextSize = 40
	ammo.TextColor3 = Color3.fromRGB(255, 255, 255)
	ammo.TextStrokeTransparency = 0.5
	ammo.TextXAlignment = Enum.TextXAlignment.Right
	ammo.Text = "0 / 0"
	ammo.Parent = gui
	self._ammoLabel = ammo

	local marker = Instance.new("TextLabel")
	marker.Name = "Hitmarker"
	marker.AnchorPoint = Vector2.new(0.5, 0.5)
	marker.Position = UDim2.fromScale(0.5, 0.5)
	marker.Size = UDim2.fromOffset(40, 40)
	marker.BackgroundTransparency = 1
	marker.Font = Enum.Font.GothamBold
	marker.TextSize = 30
	marker.Text = "✕"
	marker.TextColor3 = Color3.fromRGB(255, 120, 120)
	marker.TextTransparency = 1
	marker.Parent = gui
	self._hitmarker = marker

	State.onChange("weapon.mag", function()
		self:_refresh()
	end)
	State.onChange("weapon.reserve", function()
		self:_refresh()
	end)
	self:_refresh()

	Net:OnClientEvent("Hitmarker", function(info)
		self:_flashHitmarker(info and info.killed == true)
	end)
end

function UIController:_refresh()
	if not self._ammoLabel then return end
	local mag = State.get("weapon.mag") or 0
	local reserve = State.get("weapon.reserve") or 0
	self._ammoLabel.Text = string.format("%d / %d", mag, reserve)
end

function UIController:_flashHitmarker(killed: boolean)
	local marker = self._hitmarker
	if not marker then return end

	marker.TextColor3 = killed and Color3.fromRGB(255, 40, 40) or Color3.fromRGB(255, 255, 255)
	marker.TextTransparency = 0
	TweenService:Create(
		marker,
		TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ TextTransparency = 1 }
	):Play()
end

return UIController
