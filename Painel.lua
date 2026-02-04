local _={}
local __=function(...)return string.char(...)end
local ___=table.concat

local g=game
local gs=g.GetService

local P=gs(g,"Players")
local R=gs(g,"RunService")
local W=gs(g,"Workspace")
local RS=gs(g,"ReplicatedStorage")

local FID=___({114,98,120,97,115,115,101,116,105,100,58,47,47,56,57,55,52,54,57,51,56,54,50,51,50,48,55})
local JID=___({114,98,120,97,115,115,101,116,105,100,58,47,47,55,54,54,57,51,51,55,50,51,48,55,57,53,56})

-- sons
local function S(c)
	local r=c:FindFirstChild("HumanoidRootPart")
	if not r then return end
	for _,s in ipairs(r:GetChildren()) do
		if s:IsA("Sound") then
			if s.Name=="Running" then s.SoundId=FID s.Volume=0.3
			elseif s.Name=="Jumping" then s.SoundId=JID s.Volume=0.3 end
		end
	end
end

for _,v in ipairs(W:GetChildren()) do
	if v:IsA("Model") and v:FindFirstChild("HumanoidRootPart") then S(v) end
end
W.ChildAdded:Connect(function(c) task.wait(1) S(c) end)

-- GUI
local LP=P.LocalPlayer
local G=Instance.new("ScreenGui",LP:WaitForChild("PlayerGui"))
G.Name="FTF_MASTER_GUI"
G.ResetOnSpawn=false

local ON=false
local OBJ={}

local function H(o,c)
	if o:FindFirstChild("ESP_HIGHLIGHT") then return end
	local h=Instance.new("Highlight")
	h.Name="ESP_HIGHLIGHT"
	h.FillColor=c
	h.OutlineColor=c
	h.FillTransparency=0.6
	h.OutlineTransparency=0.1
	h.Parent=o
	table.insert(OBJ,o)
end

local function E()
	for _,p in ipairs(P:GetPlayers()) do
		if p~=LP and p.Character then H(p.Character,Color3.fromRGB(255,0,0)) end
	end
	for _,m in ipairs(W:GetDescendants()) do
		if m:IsA("Model") then
			local n=m.Name:lower()
			if n:find("door") or n:find("exit") then
				H(m,Color3.fromRGB(255,220,0))
			end
		end
	end
end

local function D()
	for _,o in ipairs(OBJ) do
		if o:FindFirstChild("ESP_HIGHLIGHT") then o.ESP_HIGHLIGHT:Destroy() end
	end
	OBJ={}
end

-- cores
local function C(p)
	if p>=1 then return Color3.fromRGB(0,255,0) end
	if p<0.5 then return Color3.fromRGB(255,255*p*2,255*p*2)
	else return Color3.fromRGB(255,255-((p-0.5)*2*255),0) end
end

-- PC + GET UP
local function PC(pc)
	if pc:FindFirstChild("ProgressBar") then return end

	local B=Instance.new("BillboardGui",pc)
	B.Name="ProgressBar"
	B.Size=UDim2.new(0,160,0,16)
	B.StudsOffset=Vector3.new(0,2.6,0)
	B.AlwaysOnTop=true
	B.Enabled=ON

	local BG=Instance.new("Frame",B)
	BG.Size=UDim2.new(1,0,1,0)
	BG.BackgroundColor3=Color3.fromRGB(0,0,0)

	local BAR=Instance.new("Frame",BG)
	BAR.Size=UDim2.new(0,0,1,0)

	local T=Instance.new("TextLabel",BG)
	T.Size=UDim2.new(1,0,1,0)
	T.BackgroundTransparency=1
	T.TextScaled=true
	T.Font=Enum.Font.SciFi
	T.TextColor3=Color3.new(1,1,1)

	local HL=Instance.new("Highlight",pc)
	HL.Name="ComputerHighlight"
	HL.Enabled=ON

	local SAVE=0
	R.Heartbeat:Connect(function()
		if not ON then return end
		local v=0

		for _,pl in ipairs(P:GetPlayers()) do
			local m=pl:FindFirstChild("TempPlayerStatsModule")
			if m then
				if m.Ragdoll.Value then
					v=math.max(v,m.GetUpProgress.Value)
					T.Text="GET UP "..math.floor(v*100).."%"
					BAR.BackgroundColor3=Color3.fromRGB(255,80,80)
				else
					v=math.max(v,m.ActionProgress.Value)
					T.Text=math.floor(v*100).."%"
					BAR.BackgroundColor3=C(v)
				end
			end
		end

		SAVE=math.max(SAVE,v)
		BAR.Size=UDim2.new(SAVE,0,1,0)

		if SAVE>=1 then
			T.Text="COMPLETED"
			HL.FillColor=Color3.fromRGB(0,255,0)
		end
	end)
end

task.spawn(function()
	local L
	while true do
		local C=tostring(RS.CurrentMap.Value)
		if C~=L then
			L=C
			local M=W:FindFirstChild(C)
			if M then
				for _,o in ipairs(M:GetChildren()) do
					if o.Name=="ComputerTable" then PC(o) end
				end
			end
		end
		task.wait(1)
	end
end)

-- botão
local B=Instance.new("TextButton",G)
B.Size=UDim2.new(0,120,0,60)
B.Position=UDim2.new(0,10,0,10)
B.BackgroundColor3=Color3.fromRGB(25,25,25)
B.BorderSizePixel=0
B.Text="OFF"
B.TextScaled=true
B.Font=Enum.Font.GothamBold
B.TextColor3=Color3.fromRGB(255,80,80)

B.MouseButton1Click:Connect(function()
	ON=not ON
	if ON then
		B.Text="ON"
		B.TextColor3=Color3.fromRGB(80,255,80)
		E()
	else
		B.Text="OFF"
		B.TextColor3=Color3.fromRGB(255,80,80)
		D()
	end
end)

print("✔ GET UP + PC PROGRESS REAL FUNCIONANDO")
