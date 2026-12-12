-- SAB Code Sniper v9.4 — TopNotification Hook + Tutorial Check
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer

local MAX_PARTS = 6
local enabled = false
local builtCode = ""
local partCount = 0
local submitLoop = false
local submitting = false
local notifyEnabled = false
local notifySound = false

local rarityOrder = {"Common","Rare","Epic","Legendary","Mythic","Brainrot God","Secret","OG"}
local rarityColors = {
    Common=Color3.fromRGB(180,180,180), Rare=Color3.fromRGB(80,140,255),
    Epic=Color3.fromRGB(180,80,255), Legendary=Color3.fromRGB(255,180,0),
    Mythic=Color3.fromRGB(255,60,60), ["Brainrot God"]=Color3.fromRGB(255,30,120),
    Secret=Color3.fromRGB(0,255,200), OG=Color3.fromRGB(255,215,0),
}
local watchedRarities = {}
for _,r in ipairs(rarityOrder) do watchedRarities[r]=false end
local watchedNames = {}

-- ============================================
-- TUTORIAL CHECK
-- ============================================
local function hasDoneTutorial()
    local pg = LocalPlayer.PlayerGui
    -- Tutorial done = TopNotification and LeftCenter both exist
    local topNotif = pg:FindFirstChild("TopNotification")
    local leftCenter = pg:FindFirstChild("LeftCenter")
    local codes = pg:FindFirstChild("Codes")
    return topNotif ~= nil and leftCenter ~= nil and codes ~= nil
end

-- ============================================
-- HELPERS
-- ============================================
local function corner(p,r) local c=Instance.new("UICorner") c.CornerRadius=UDim.new(0,r or 8) c.Parent=p end
local function grad(p,c0,c1,rot) local g=Instance.new("UIGradient") g.Color=ColorSequence.new(c0,c1) g.Rotation=rot or 0 g.Parent=p end
local function stroke(p,col,th) local s=Instance.new("UIStroke") s.Color=col or Color3.fromRGB(40,40,60) s.Thickness=th or 1 s.Parent=p return s end
local FONT=Enum.Font.Gotham local FONTB=Enum.Font.GothamBold
local function lbl(parent,props)
    local l=Instance.new("TextLabel") l.BackgroundTransparency=1 l.Font=FONTB l.TextXAlignment=Enum.TextXAlignment.Left l.ZIndex=props.z or 5
    for k,v in pairs(props) do if k~="z" then pcall(function() l[k]=v end) end end l.Parent=parent return l
end
local function hov(b,bg,h)
    b.MouseEnter:Connect(function() TweenService:Create(b,TweenInfo.new(0.12),{BackgroundColor3=h}):Play() end)
    b.MouseLeave:Connect(function() TweenService:Create(b,TweenInfo.new(0.12),{BackgroundColor3=bg}):Play() end)
end

-- ============================================
-- SOUND
-- ============================================
local alertSound=Instance.new("Sound") alertSound.SoundId="rbxassetid://6518811702" alertSound.Volume=1 alertSound.Parent=LocalPlayer.PlayerGui
local function playAlert() if notifySound then alertSound:Play() end end

-- ============================================
-- SUBMIT
-- ============================================
local function trySubmit(code)
    if submitting then return false end
    local gui=LocalPlayer.PlayerGui:FindFirstChild("Codes")
    if not gui then return false end
    local CodesF=gui:FindFirstChild("Codes") if not CodesF then return false end
    local CR=CodesF:FindFirstChild("CodeRedeem")
    local tb=CR and CR:FindFirstChild("TextBox")
    local cb=CodesF:FindFirstChild("Confirm")
    if not tb or not cb then return false end
    submitting=true tb.Text=code task.wait(0.05)
    local fired=false
    pcall(function() firesignal(cb.Activated) fired=true end)
    if not fired then pcall(function() local pos=cb.AbsolutePosition+cb.AbsoluteSize/2 mousemoveabs(pos.X,pos.Y) task.wait(0.03) mouse1click() fired=true end) end
    task.wait(0.5) submitting=false return fired
end

local function startFastLoop(code)
    submitLoop=true
    task.spawn(function()
        while submitLoop and enabled do
            if builtCode==code and not submitting then
                local gui=LocalPlayer.PlayerGui:FindFirstChild("Codes")
                if gui then trySubmit(code) end
            end
            task.wait(0.3)
        end
    end)
end

-- ============================================
-- DESTROY OLD
-- ============================================
local old=LocalPlayer.PlayerGui:FindFirstChild("SniperV94") if old then old:Destroy() end
local SG=Instance.new("ScreenGui") SG.Name="SniperV94" SG.ResetOnSpawn=false SG.ZIndexBehavior=Enum.ZIndexBehavior.Sibling SG.DisplayOrder=999 SG.Parent=LocalPlayer.PlayerGui

-- ============================================
-- CODE BANNER (top)
-- ============================================
local Banner=Instance.new("Frame") Banner.Size=UDim2.new(0,460,0,72) Banner.Position=UDim2.new(0.5,-230,-0.15,0) Banner.BackgroundColor3=Color3.fromRGB(7,7,16) Banner.BorderSizePixel=0 Banner.ZIndex=30 Banner.Visible=false Banner.Parent=SG
corner(Banner,14) stroke(Banner,Color3.fromRGB(0,170,255),1.5) grad(Banner,Color3.fromRGB(10,3,28),Color3.fromRGB(3,16,34),135)
local BStrip=Instance.new("Frame") BStrip.Size=UDim2.new(0,3,1,-16) BStrip.Position=UDim2.new(0,10,0,8) BStrip.BackgroundColor3=Color3.fromRGB(0,180,255) BStrip.BorderSizePixel=0 BStrip.ZIndex=31 BStrip.Parent=Banner corner(BStrip,4) grad(BStrip,Color3.fromRGB(120,0,255),Color3.fromRGB(0,220,255))
lbl(Banner,{Size=UDim2.new(0,320,0,15),Position=UDim2.new(0,20,0,8),Text="📢  SAMMY ANNOUNCEMENT",TextColor3=Color3.fromRGB(0,160,255),TextSize=9,LetterSpacing=3,z=31})
local BWord=lbl(Banner,{Size=UDim2.new(0,310,0,32),Position=UDim2.new(0,20,0,26),Text="...",TextColor3=Color3.fromRGB(255,255,255),TextSize=22,z=31})
local BTag=Instance.new("TextLabel") BTag.Size=UDim2.new(0,62,0,44) BTag.Position=UDim2.new(1,-74,0.5,-22) BTag.BackgroundColor3=Color3.fromRGB(0,18,42) BTag.Text="1/6" BTag.TextColor3=Color3.fromRGB(0,215,255) BTag.TextSize=16 BTag.Font=FONTB BTag.ZIndex=31 BTag.BorderSizePixel=0 BTag.Parent=Banner corner(BTag,8) stroke(BTag,Color3.fromRGB(0,90,170))
local bTw=nil
local function showCodeBanner(word,part)
    BWord.Text=word BTag.Text=part.."/"..MAX_PARTS Banner.Visible=true Banner.Position=UDim2.new(0.5,-230,-0.15,0)
    if bTw then bTw:Cancel() end
    TweenService:Create(Banner,TweenInfo.new(0.4,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Position=UDim2.new(0.5,-230,0.03,0)}):Play()
    task.delay(3,function()
        if not Banner.Visible then return end
        bTw=TweenService:Create(Banner,TweenInfo.new(0.25,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=UDim2.new(0.5,-230,-0.15,0)})
        bTw:Play() bTw.Completed:Once(function() Banner.Visible=false end)
    end)
end

-- ============================================
-- SPAWN BANNER (bottom)
-- ============================================
local SpawnBanner=Instance.new("Frame") SpawnBanner.Size=UDim2.new(0,440,0,86) SpawnBanner.Position=UDim2.new(0.5,-220,1.1,0) SpawnBanner.BackgroundColor3=Color3.fromRGB(6,6,14) SpawnBanner.BorderSizePixel=0 SpawnBanner.ZIndex=30 SpawnBanner.Visible=false SpawnBanner.Parent=SG
corner(SpawnBanner,14) local SBStroke=stroke(SpawnBanner,Color3.fromRGB(255,180,0),1.5) grad(SpawnBanner,Color3.fromRGB(18,8,0),Color3.fromRGB(6,6,14),135)
local SBLeft=Instance.new("Frame") SBLeft.Size=UDim2.new(0,4,1,-18) SBLeft.Position=UDim2.new(0,10,0,9) SBLeft.BorderSizePixel=0 SBLeft.ZIndex=31 SBLeft.Parent=SpawnBanner SBLeft.BackgroundColor3=Color3.fromRGB(255,180,0) corner(SBLeft,4)
lbl(SpawnBanner,{Size=UDim2.new(0,300,0,15),Position=UDim2.new(0,22,0,8),Text="🧠  BRAINROT SPAWNED NEARBY",TextColor3=Color3.fromRGB(255,180,0),TextSize=9,LetterSpacing=3,z=31})
local SBName=lbl(SpawnBanner,{Size=UDim2.new(0,280,0,26),Position=UDim2.new(0,22,0,26),Text="Unknown",TextColor3=Color3.fromRGB(255,255,255),TextSize=18,z=31})
local SBExtra=lbl(SpawnBanner,{Size=UDim2.new(0,280,0,14),Position=UDim2.new(0,22,0,55),Text="",TextColor3=Color3.fromRGB(150,150,170),TextSize=10,Font=FONT,z=31})
local SBBadge=Instance.new("TextLabel") SBBadge.Size=UDim2.new(0,94,0,52) SBBadge.Position=UDim2.new(1,-106,0.5,-26) SBBadge.BackgroundColor3=Color3.fromRGB(18,8,0) SBBadge.Text="???" SBBadge.TextColor3=Color3.fromRGB(255,200,0) SBBadge.TextSize=12 SBBadge.Font=FONTB SBBadge.ZIndex=31 SBBadge.BorderSizePixel=0 SBBadge.TextWrapped=true SBBadge.Parent=SpawnBanner corner(SBBadge,10) local SBBadgeStroke=stroke(SBBadge,Color3.fromRGB(180,100,0))
local sTw=nil
local function showSpawnBanner(name,rarity,extra)
    local col=rarityColors[rarity] or Color3.fromRGB(255,180,0)
    SBName.Text=name or "Unknown" SBBadge.Text=rarity or "???" SBBadge.TextColor3=col SBBadgeStroke.Color=col SBStroke.Color=col SBLeft.BackgroundColor3=col SBExtra.Text=extra or ""
    SpawnBanner.Visible=true SpawnBanner.Position=UDim2.new(0.5,-220,1.1,0)
    if sTw then sTw:Cancel() end
    TweenService:Create(SpawnBanner,TweenInfo.new(0.4,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Position=UDim2.new(0.5,-220,0.87,0)}):Play()
    task.delay(5,function()
        if not SpawnBanner.Visible then return end
        sTw=TweenService:Create(SpawnBanner,TweenInfo.new(0.25,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=UDim2.new(0.5,-220,1.1,0)})
        sTw:Play() sTw.Completed:Once(function() SpawnBanner.Visible=false end)
    end)
end

-- ============================================
-- SPAWN HOOK
-- ============================================
local function shouldNotify(name,rarity)
    if not notifyEnabled then return false end
    if name and #watchedNames>0 then
        for _,wn in ipairs(watchedNames) do if name:lower():find(wn:lower()) then return true end end
    end
    if rarity and watchedRarities[rarity] then return true end
    return false
end
local addLog
workspace.DescendantAdded:Connect(function(obj)
    if not obj:IsA("TextLabel") or obj.Name~="Rarity" then return end
    task.wait(0.3)
    local overhead=obj.Parent
    local rarity=obj.Text
    if rarity=="Rarity" or rarity=="" then task.wait(0.4) rarity=obj.Text end
    if rarity=="Rarity" or rarity=="" then return end
    local nameLbl=overhead:FindFirstChild("DisplayName")
    local brainrotName=(nameLbl and nameLbl.Text~="") and nameLbl.Text or "Unknown"
    local genLbl=overhead:FindFirstChild("Generation") local priceLbl=overhead:FindFirstChild("Price")
    local extra="" if genLbl and priceLbl and genLbl.Text~="" then extra=genLbl.Text.."  •  "..priceLbl.Text end
    if not shouldNotify(brainrotName,rarity) then return end
    playAlert() showSpawnBanner(brainrotName,rarity,extra)
    if addLog then addLog("🧠 "..brainrotName.." ["..rarity.."]",rarityColors[rarity] or Color3.fromRGB(255,180,0)) end
end)

-- ============================================
-- MAIN FRAME
-- ============================================
local W,H=330,490
local Main=Instance.new("Frame") Main.Name="Main" Main.Size=UDim2.new(0,W,0,H) Main.Position=UDim2.new(1,-W-16,0.5,-H/2) Main.BackgroundColor3=Color3.fromRGB(9,9,16) Main.BorderSizePixel=0 Main.Active=true Main.Draggable=true Main.ZIndex=2 Main.ClipsDescendants=false Main.Parent=SG
corner(Main,16) grad(Main,Color3.fromRGB(12,8,24),Color3.fromRGB(7,12,20),140) stroke(Main,Color3.fromRGB(26,26,46))
local Glow=Instance.new("Frame") Glow.Size=UDim2.new(1,0,0,2) Glow.BackgroundColor3=Color3.fromRGB(0,180,255) Glow.BorderSizePixel=0 Glow.ZIndex=3 Glow.Parent=Main grad(Glow,Color3.fromRGB(100,0,255),Color3.fromRGB(0,230,180))

-- HEADER
local Hdr=Instance.new("Frame") Hdr.Size=UDim2.new(1,0,0,56) Hdr.Position=UDim2.new(0,0,0,2) Hdr.BackgroundTransparency=1 Hdr.ZIndex=3 Hdr.Parent=Main
local Logo=Instance.new("Frame") Logo.Size=UDim2.new(0,36,0,36) Logo.Position=UDim2.new(0,14,0.5,-18) Logo.BackgroundColor3=Color3.fromRGB(0,45,105) Logo.BorderSizePixel=0 Logo.ZIndex=4 Logo.Parent=Hdr corner(Logo,10) grad(Logo,Color3.fromRGB(80,0,200),Color3.fromRGB(0,160,255))
local LT=Instance.new("TextLabel") LT.Size=UDim2.new(1,0,1,0) LT.BackgroundTransparency=1 LT.Text="🧠" LT.TextSize=20 LT.Font=FONTB LT.ZIndex=5 LT.Parent=Logo
lbl(Hdr,{Size=UDim2.new(0,200,0,20),Position=UDim2.new(0,58,0,9),Text="CODE SNIPER",TextColor3=Color3.fromRGB(240,240,255),TextSize=15,z=4})
lbl(Hdr,{Size=UDim2.new(0,220,0,13),Position=UDim2.new(0,58,0,29),Text="Steal a Brainrot  •  SpyderSammy",TextColor3=Color3.fromRGB(55,55,88),TextSize=10,Font=FONT,z=4})
local function wBtn(icon,xOff,bg,hv)
    local b=Instance.new("TextButton") b.Size=UDim2.new(0,22,0,22) b.Position=UDim2.new(1,xOff,0.5,-11) b.BackgroundColor3=bg b.Text=icon b.TextColor3=Color3.fromRGB(220,220,220) b.TextSize=11 b.Font=FONTB b.BorderSizePixel=0 b.ZIndex=5 b.Parent=Hdr corner(b,20) hov(b,bg,hv) return b
end
local BClose=wBtn("✕",-14,Color3.fromRGB(140,22,22),Color3.fromRGB(205,40,40))
local BMin=wBtn("−",-40,Color3.fromRGB(28,28,48),Color3.fromRGB(50,50,80))
local BFocus=wBtn("⊙",-66,Color3.fromRGB(14,42,18),Color3.fromRGB(0,155,65))
local HDivider=Instance.new("Frame") HDivider.Size=UDim2.new(1,-24,0,1) HDivider.Position=UDim2.new(0,12,0,58) HDivider.BackgroundColor3=Color3.fromRGB(24,24,40) HDivider.BorderSizePixel=0 HDivider.ZIndex=3 HDivider.Parent=Main

-- TAB BAR
local TabBar=Instance.new("Frame") TabBar.Size=UDim2.new(1,-24,0,30) TabBar.Position=UDim2.new(0,12,0,64) TabBar.BackgroundColor3=Color3.fromRGB(7,7,14) TabBar.BorderSizePixel=0 TabBar.ZIndex=3 TabBar.Parent=Main corner(TabBar,10) stroke(TabBar,Color3.fromRGB(20,20,36))
local tabPages={}
local function makeTab(label,x,w)
    local tb=Instance.new("TextButton") tb.Size=UDim2.new(0,w,1,-4) tb.Position=UDim2.new(0,x,0,2) tb.BackgroundColor3=Color3.fromRGB(13,13,22) tb.Text=label tb.TextColor3=Color3.fromRGB(90,90,115) tb.TextSize=11 tb.Font=FONTB tb.BorderSizePixel=0 tb.ZIndex=4 tb.Parent=TabBar corner(tb,7) return tb
end
local TabSniper=makeTab("⚡  SNIPER",2,110)
local TabNotify=makeTab("🧠  NOTIFIER",116,122)
local function setTab(name)
    for tname,page in pairs(tabPages) do page.Visible=(tname==name) end
    if name=="sniper" then TabSniper.BackgroundColor3=Color3.fromRGB(0,45,105) TabSniper.TextColor3=Color3.fromRGB(0,200,255) TabNotify.BackgroundColor3=Color3.fromRGB(13,13,22) TabNotify.TextColor3=Color3.fromRGB(90,90,115)
    else TabNotify.BackgroundColor3=Color3.fromRGB(50,24,0) TabNotify.TextColor3=Color3.fromRGB(255,175,0) TabSniper.BackgroundColor3=Color3.fromRGB(13,13,22) TabSniper.TextColor3=Color3.fromRGB(90,90,115) end
end
TabSniper.MouseButton1Click:Connect(function() setTab("sniper") end)
TabNotify.MouseButton1Click:Connect(function() setTab("notify") end)

-- ============================================
-- TUTORIAL WARNING BANNER
-- ============================================
local TutWarn=Instance.new("Frame") TutWarn.Size=UDim2.new(1,-24,0,38) TutWarn.Position=UDim2.new(0,12,0,100) TutWarn.BackgroundColor3=Color3.fromRGB(50,20,0) TutWarn.BorderSizePixel=0 TutWarn.ZIndex=4 TutWarn.Parent=Main TutWarn.Visible=false
corner(TutWarn,10) stroke(TutWarn,Color3.fromRGB(255,140,0),1.5)
lbl(TutWarn,{Size=UDim2.new(1,-16,1,0),Position=UDim2.new(0,12,0,0),Text="⚠️  Complete the tutorial first! Open shop & buy a brainrot.",TextColor3=Color3.fromRGB(255,180,60),TextSize=10,Font=FONT,TextWrapped=true,z=5})

-- ============================================
-- SNIPER PAGE
-- ============================================
local SP=Instance.new("Frame") SP.Size=UDim2.new(1,0,1,-100) SP.Position=UDim2.new(0,0,0,100) SP.BackgroundTransparency=1 SP.ZIndex=3 SP.ClipsDescendants=false SP.Parent=Main
tabPages["sniper"]=SP
local P=14

local SR=Instance.new("Frame") SR.Size=UDim2.new(1,-P*2,0,38) SR.Position=UDim2.new(0,P,0,8) SR.BackgroundColor3=Color3.fromRGB(11,11,20) SR.BorderSizePixel=0 SR.ZIndex=4 SR.Parent=SP corner(SR,10) stroke(SR,Color3.fromRGB(22,22,40))
local Dot=Instance.new("Frame") Dot.Size=UDim2.new(0,9,0,9) Dot.Position=UDim2.new(0,12,0.5,-4.5) Dot.BackgroundColor3=Color3.fromRGB(205,40,40) Dot.BorderSizePixel=0 Dot.ZIndex=5 Dot.Parent=SR corner(Dot,20)
local StatTxt=lbl(SR,{Size=UDim2.new(1,-74,1,0),Position=UDim2.new(0,28,0,0),Text="OFFLINE  —  Waiting",TextColor3=Color3.fromRGB(130,130,160),TextSize=11,z=5})
local Badge=Instance.new("TextLabel") Badge.Size=UDim2.new(0,48,0,26) Badge.Position=UDim2.new(1,-56,0.5,-13) Badge.BackgroundColor3=Color3.fromRGB(0,14,34) Badge.Text="0 / 6" Badge.TextColor3=Color3.fromRGB(0,195,255) Badge.TextSize=11 Badge.Font=FONTB Badge.ZIndex=5 Badge.BorderSizePixel=0 Badge.Parent=SR corner(Badge,7)

local CC=Instance.new("Frame") CC.Size=UDim2.new(1,-P*2,0,56) CC.Position=UDim2.new(0,P,0,54) CC.BackgroundColor3=Color3.fromRGB(0,8,22) CC.BorderSizePixel=0 CC.ZIndex=4 CC.Parent=SP corner(CC,12) stroke(CC,Color3.fromRGB(0,60,140)) grad(CC,Color3.fromRGB(0,8,26),Color3.fromRGB(3,16,42),135)
lbl(CC,{Size=UDim2.new(1,-16,0,13),Position=UDim2.new(0,12,0,8),Text="CURRENT CODE",TextColor3=Color3.fromRGB(0,120,200),TextSize=9,LetterSpacing=2,z=5})
local CodeVal=lbl(CC,{Size=UDim2.new(1,-16,0,28),Position=UDim2.new(0,12,0,22),Text="—",TextColor3=Color3.fromRGB(0,245,165),TextSize=21,z=5})

local PBG=Instance.new("Frame") PBG.Size=UDim2.new(1,-P*2,0,5) PBG.Position=UDim2.new(0,P,0,118) PBG.BackgroundColor3=Color3.fromRGB(14,14,28) PBG.BorderSizePixel=0 PBG.ZIndex=4 PBG.Parent=SP corner(PBG,20)
local PFill=Instance.new("Frame") PFill.Size=UDim2.new(0,0,1,0) PFill.BackgroundColor3=Color3.fromRGB(0,180,255) PFill.BorderSizePixel=0 PFill.ZIndex=5 PFill.Parent=PBG corner(PFill,20) grad(PFill,Color3.fromRGB(100,0,255),Color3.fromRGB(0,255,180))

lbl(SP,{Size=UDim2.new(1,-P*2,0,13),Position=UDim2.new(0,P,0,131),Text="ACTIVITY LOG",TextColor3=Color3.fromRGB(44,44,70),TextSize=9,LetterSpacing=3,z=4})
local LogBG=Instance.new("Frame") LogBG.Size=UDim2.new(1,-P*2,0,96) LogBG.Position=UDim2.new(0,P,0,147) LogBG.BackgroundColor3=Color3.fromRGB(5,5,11) LogBG.BorderSizePixel=0 LogBG.ZIndex=4 LogBG.Parent=SP corner(LogBG,10) stroke(LogBG,Color3.fromRGB(16,16,30))
local LS=Instance.new("ScrollingFrame") LS.Size=UDim2.new(1,-8,1,-8) LS.Position=UDim2.new(0,4,0,4) LS.BackgroundTransparency=1 LS.ScrollBarThickness=2 LS.ScrollBarImageColor3=Color3.fromRGB(0,110,200) LS.CanvasSize=UDim2.new(0,0,0,0) LS.AutomaticCanvasSize=Enum.AutomaticSize.Y LS.BorderSizePixel=0 LS.ZIndex=5 LS.Parent=LogBG
local LL=Instance.new("UIListLayout") LL.Padding=UDim.new(0,2) LL.SortOrder=Enum.SortOrder.LayoutOrder LL.Parent=LS
local li=0
addLog=function(txt,col)
    li+=1
    local f=Instance.new("Frame") f.Size=UDim2.new(1,-4,0,15) f.BackgroundTransparency=1 f.LayoutOrder=li f.ZIndex=6 f.Parent=LS
    local t=Instance.new("TextLabel") t.Size=UDim2.new(1,0,1,0) t.BackgroundTransparency=1 t.Text=txt t.TextColor3=col or Color3.fromRGB(130,130,160) t.TextSize=11 t.Font=FONT t.TextXAlignment=Enum.TextXAlignment.Left t.ZIndex=6 t.Parent=f
    task.defer(function() LS.CanvasPosition=Vector2.new(0,math.huge) end)
end

local FADiv=Instance.new("Frame") FADiv.Size=UDim2.new(1,-P*2,0,1) FADiv.Position=UDim2.new(0,P,0,251) FADiv.BackgroundColor3=Color3.fromRGB(20,20,36) FADiv.BorderSizePixel=0 FADiv.ZIndex=4 FADiv.Parent=SP
lbl(SP,{Size=UDim2.new(1,-P*2,0,13),Position=UDim2.new(0,P,0,259),Text="📢  FAKE ANNOUNCEMENT",TextColor3=Color3.fromRGB(44,44,70),TextSize=9,LetterSpacing=3,z=4})
local FARow=Instance.new("Frame") FARow.Size=UDim2.new(1,-P*2,0,36) FARow.Position=UDim2.new(0,P,0,276) FARow.BackgroundTransparency=1 FARow.ZIndex=4 FARow.Parent=SP
local FI=Instance.new("TextBox") FI.Size=UDim2.new(1,-74,1,0) FI.BackgroundColor3=Color3.fromRGB(11,11,20) FI.Text="" FI.PlaceholderText="Type a word..." FI.PlaceholderColor3=Color3.fromRGB(44,44,68) FI.TextColor3=Color3.fromRGB(210,210,255) FI.TextSize=12 FI.Font=FONT FI.ClearTextOnFocus=false FI.BorderSizePixel=0 FI.ZIndex=5 FI.Parent=FARow corner(FI,9)
local FIS=stroke(FI,Color3.fromRGB(28,28,48)) FI.Focused:Connect(function() TweenService:Create(FIS,TweenInfo.new(0.15),{Color=Color3.fromRGB(0,155,255),Thickness=1.5}):Play() end) FI.FocusLost:Connect(function() TweenService:Create(FIS,TweenInfo.new(0.15),{Color=Color3.fromRGB(28,28,48),Thickness=1}):Play() end)
local FB=Instance.new("TextButton") FB.Size=UDim2.new(0,66,1,0) FB.Position=UDim2.new(1,-66,0,0) FB.BackgroundColor3=Color3.fromRGB(0,46,112) FB.Text="⚡ FIRE" FB.TextColor3=Color3.fromRGB(0,195,255) FB.TextSize=11 FB.Font=FONTB FB.BorderSizePixel=0 FB.ZIndex=5 FB.Parent=FARow corner(FB,9) stroke(FB,Color3.fromRGB(0,80,180)) hov(FB,Color3.fromRGB(0,46,112),Color3.fromRGB(0,75,165))

local BR=Instance.new("Frame") BR.Size=UDim2.new(1,-P*2,0,36) BR.Position=UDim2.new(0,P,0,328) BR.BackgroundTransparency=1 BR.ZIndex=4 BR.Parent=SP
local function bBtn(txt,xsc,wsc,bg,bgh,tc)
    local b=Instance.new("TextButton") b.Size=UDim2.new(wsc,-5,1,0) b.Position=UDim2.new(xsc,2,0,0) b.BackgroundColor3=bg b.Text=txt b.TextColor3=tc b.TextSize=11 b.Font=FONTB b.BorderSizePixel=0 b.ZIndex=5 b.Parent=BR corner(b,9) hov(b,bg,bgh) return b
end
local TBtn=bBtn("▶  ENABLE",0,0.45,Color3.fromRGB(5,24,5),Color3.fromRGB(10,40,10),Color3.fromRGB(0,205,85))
local RBtn=bBtn("↺  RESET",0.45,0.3,Color3.fromRGB(24,14,3),Color3.fromRGB(40,24,5),Color3.fromRGB(255,155,20))
local CBtn=bBtn("✕  LOG",0.75,0.25,Color3.fromRGB(22,5,5),Color3.fromRGB(38,9,9),Color3.fromRGB(205,45,45))

-- ============================================
-- NOTIFIER PAGE
-- ============================================
local NP=Instance.new("Frame") NP.Size=UDim2.new(1,0,1,-100) NP.Position=UDim2.new(0,0,0,100) NP.BackgroundTransparency=1 NP.ZIndex=3 NP.ClipsDescendants=false NP.Visible=false NP.Parent=Main
tabPages["notify"]=NP
local function mkToggle(parent,label,default,yPos,callback)
    local row=Instance.new("Frame") row.Size=UDim2.new(1,-P*2,0,34) row.Position=UDim2.new(0,P,0,yPos) row.BackgroundColor3=Color3.fromRGB(11,11,20) row.BorderSizePixel=0 row.ZIndex=4 row.Parent=parent corner(row,9) stroke(row,Color3.fromRGB(22,22,38))
    lbl(row,{Size=UDim2.new(1,-68,1,0),Position=UDim2.new(0,12,0,0),Text=label,TextColor3=Color3.fromRGB(185,185,205),TextSize=12,z=5})
    local state=default
    local btn=Instance.new("TextButton") btn.Size=UDim2.new(0,52,0,22) btn.Position=UDim2.new(1,-58,0.5,-11) btn.BackgroundColor3=state and Color3.fromRGB(0,140,65) or Color3.fromRGB(65,14,14) btn.Text=state and "ON" or "OFF" btn.TextColor3=Color3.fromRGB(255,255,255) btn.TextSize=10 btn.Font=FONTB btn.BorderSizePixel=0 btn.ZIndex=5 btn.Parent=row corner(btn,7)
    btn.MouseButton1Click:Connect(function() state=not state btn.Text=state and "ON" or "OFF" btn.BackgroundColor3=state and Color3.fromRGB(0,140,65) or Color3.fromRGB(65,14,14) callback(state) end)
    return btn
end
mkToggle(NP,"Notifier Enabled",false,6,function(v) notifyEnabled=v end)
mkToggle(NP,"Sound Alert",false,46,function(v) notifySound=v end)
lbl(NP,{Size=UDim2.new(1,-P*2,0,13),Position=UDim2.new(0,P,0,90),Text="RARITIES  (lowest → highest)",TextColor3=Color3.fromRGB(44,44,70),TextSize=9,LetterSpacing=3,z=4})
local RGrid=Instance.new("Frame") RGrid.Size=UDim2.new(1,-P*2,0,118) RGrid.Position=UDim2.new(0,P,0,106) RGrid.BackgroundColor3=Color3.fromRGB(7,7,13) RGrid.BorderSizePixel=0 RGrid.ZIndex=4 RGrid.Parent=NP corner(RGrid,12) stroke(RGrid,Color3.fromRGB(18,18,32))
local RGL=Instance.new("UIGridLayout") RGL.CellSize=UDim2.new(0.5,-6,0,30) RGL.CellPadding=UDim2.new(0,4,0,4) RGL.SortOrder=Enum.SortOrder.LayoutOrder RGL.Parent=RGrid
local RGP=Instance.new("UIPadding") RGP.PaddingLeft=UDim.new(0,5) RGP.PaddingRight=UDim.new(0,5) RGP.PaddingTop=UDim.new(0,5) RGP.Parent=RGrid
for i,rarity in ipairs(rarityOrder) do
    local col=rarityColors[rarity] or Color3.fromRGB(180,180,180)
    local rb=Instance.new("TextButton") rb.BackgroundColor3=Color3.fromRGB(13,13,21) rb.Text="○  "..rarity rb.TextColor3=Color3.fromRGB(80,80,100) rb.TextSize=10 rb.Font=FONTB rb.BorderSizePixel=0 rb.ZIndex=5 rb.LayoutOrder=i rb.Parent=RGrid corner(rb,7)
    local rsk=stroke(rb,Color3.fromRGB(24,24,38),0.5)
    rb.MouseButton1Click:Connect(function()
        watchedRarities[rarity]=not watchedRarities[rarity] local v=watchedRarities[rarity]
        rb.Text=(v and "✓  " or "○  ")..rarity rb.TextColor3=v and col or Color3.fromRGB(80,80,100)
        local dc=v and Color3.fromRGB(math.floor(col.R*255*0.22)/255,math.floor(col.G*255*0.22)/255,math.floor(col.B*255*0.22)/255) or Color3.fromRGB(13,13,21)
        rb.BackgroundColor3=dc rsk.Color=v and col or Color3.fromRGB(24,24,38) rsk.Thickness=v and 1 or 0.5
    end)
end
lbl(NP,{Size=UDim2.new(1,-P*2,0,13),Position=UDim2.new(0,P,0,234),Text="WATCH SPECIFIC NAMES",TextColor3=Color3.fromRGB(44,44,70),TextSize=9,LetterSpacing=3,z=4})
local NARow=Instance.new("Frame") NARow.Size=UDim2.new(1,-P*2,0,34) NARow.Position=UDim2.new(0,P,0,250) NARow.BackgroundTransparency=1 NARow.ZIndex=4 NARow.Parent=NP
local NI=Instance.new("TextBox") NI.Size=UDim2.new(1,-72,1,0) NI.BackgroundColor3=Color3.fromRGB(11,11,20) NI.Text="" NI.PlaceholderText="e.g. Skibidi, Titan..." NI.PlaceholderColor3=Color3.fromRGB(44,44,68) NI.TextColor3=Color3.fromRGB(210,210,255) NI.TextSize=11 NI.Font=FONT NI.ClearTextOnFocus=false NI.BorderSizePixel=0 NI.ZIndex=5 NI.Parent=NARow corner(NI,9)
local NIS=stroke(NI,Color3.fromRGB(28,28,48)) NI.Focused:Connect(function() TweenService:Create(NIS,TweenInfo.new(0.15),{Color=Color3.fromRGB(255,175,0),Thickness=1.5}):Play() end) NI.FocusLost:Connect(function() TweenService:Create(NIS,TweenInfo.new(0.15),{Color=Color3.fromRGB(28,28,48),Thickness=1}):Play() end)
local NAB=Instance.new("TextButton") NAB.Size=UDim2.new(0,64,1,0) NAB.Position=UDim2.new(1,-64,0,0) NAB.BackgroundColor3=Color3.fromRGB(42,20,0) NAB.Text="+ ADD" NAB.TextColor3=Color3.fromRGB(255,175,0) NAB.TextSize=10 NAB.Font=FONTB NAB.BorderSizePixel=0 NAB.ZIndex=5 NAB.Parent=NARow corner(NAB,9) stroke(NAB,Color3.fromRGB(150,85,0)) hov(NAB,Color3.fromRGB(42,20,0),Color3.fromRGB(68,32,0))
local NLB=Instance.new("Frame") NLB.Size=UDim2.new(1,-P*2,0,68) NLB.Position=UDim2.new(0,P,0,290) NLB.BackgroundColor3=Color3.fromRGB(5,5,11) NLB.BorderSizePixel=0 NLB.ZIndex=4 NLB.Parent=NP corner(NLB,9) stroke(NLB,Color3.fromRGB(16,16,30))
local NLS=Instance.new("ScrollingFrame") NLS.Size=UDim2.new(1,-8,1,-8) NLS.Position=UDim2.new(0,4,0,4) NLS.BackgroundTransparency=1 NLS.ScrollBarThickness=2 NLS.ScrollBarImageColor3=Color3.fromRGB(255,175,0) NLS.CanvasSize=UDim2.new(0,0,0,0) NLS.AutomaticCanvasSize=Enum.AutomaticSize.Y NLS.BorderSizePixel=0 NLS.ZIndex=5 NLS.Parent=NLB
local NLL2=Instance.new("UIListLayout") NLL2.Padding=UDim.new(0,2) NLL2.SortOrder=Enum.SortOrder.LayoutOrder NLL2.Parent=NLS
local emptyL=lbl(NLS,{Size=UDim2.new(1,0,0,20),Text="No names added",TextColor3=Color3.fromRGB(46,46,70),TextSize=11,Font=FONT,z=6}) emptyL.TextXAlignment=Enum.TextXAlignment.Center
local function refreshNames()
    for _,v in ipairs(NLS:GetChildren()) do if v:IsA("Frame") then v:Destroy() end end
    emptyL.Visible=#watchedNames==0
    for i,name in ipairs(watchedNames) do
        local nrow=Instance.new("Frame") nrow.Size=UDim2.new(1,-4,0,20) nrow.BackgroundColor3=Color3.fromRGB(14,10,0) nrow.BorderSizePixel=0 nrow.ZIndex=6 nrow.LayoutOrder=i nrow.Parent=NLS corner(nrow,4)
        local nl=Instance.new("TextLabel") nl.Size=UDim2.new(1,-28,1,0) nl.Position=UDim2.new(0,8,0,0) nl.BackgroundTransparency=1 nl.Text=name nl.TextColor3=Color3.fromRGB(255,190,70) nl.TextSize=11 nl.Font=FONTB nl.TextXAlignment=Enum.TextXAlignment.Left nl.ZIndex=7 nl.Parent=nrow
        local xb=Instance.new("TextButton") xb.Size=UDim2.new(0,20,0,16) xb.Position=UDim2.new(1,-22,0.5,-8) xb.BackgroundColor3=Color3.fromRGB(68,14,14) xb.Text="✕" xb.TextColor3=Color3.fromRGB(255,65,65) xb.TextSize=9 xb.Font=FONTB xb.BorderSizePixel=0 xb.ZIndex=7 xb.Parent=nrow corner(xb,4)
        local idx=i xb.MouseButton1Click:Connect(function() table.remove(watchedNames,idx) refreshNames() end)
    end
end
refreshNames()
NAB.MouseButton1Click:Connect(function() local n=NI.Text:match("^%s*(.-)%s*$") if n=="" then return end table.insert(watchedNames,n) NI.Text="" refreshNames() end)
local TestBtn=Instance.new("TextButton") TestBtn.Size=UDim2.new(1,-P*2,0,32) TestBtn.Position=UDim2.new(0,P,0,366) TestBtn.BackgroundColor3=Color3.fromRGB(16,8,0) TestBtn.Text="🔔  TEST NOTIFICATION" TestBtn.TextColor3=Color3.fromRGB(255,175,0) TestBtn.TextSize=11 TestBtn.Font=FONTB TestBtn.BorderSizePixel=0 TestBtn.ZIndex=4 TestBtn.Parent=NP corner(TestBtn,9) stroke(TestBtn,Color3.fromRGB(150,85,0)) hov(TestBtn,Color3.fromRGB(16,8,0),Color3.fromRGB(32,16,0))
TestBtn.MouseButton1Click:Connect(function() playAlert() showSpawnBanner("Cappuccino Assassino","Epic","$75/s  •  Gold  •  $10K") end)

-- PILL
local Pill=Instance.new("TextButton") Pill.Size=UDim2.new(0,136,0,30) Pill.Position=UDim2.new(0.5,-68,0,10) Pill.BackgroundColor3=Color3.fromRGB(9,9,18) Pill.Text="🧠  CODE SNIPER" Pill.TextColor3=Color3.fromRGB(0,180,255) Pill.TextSize=11 Pill.Font=FONTB Pill.BorderSizePixel=0 Pill.Active=true Pill.Draggable=true Pill.Visible=false Pill.ZIndex=10 Pill.Parent=SG corner(Pill,20) stroke(Pill,Color3.fromRGB(0,120,205))

-- ============================================
-- LOGIC
-- ============================================
local function updateUI()
    local pct=math.clamp(partCount/MAX_PARTS,0,1)
    TweenService:Create(PFill,TweenInfo.new(0.3),{Size=UDim2.new(pct,0,1,0)}):Play()
    Badge.Text=partCount.." / "..MAX_PARTS
end

local function handleWord(word)
    if not enabled then return end
    -- Tutorial check
    if not hasDoneTutorial() then
        TutWarn.Visible=true
        addLog("⚠️  Finish tutorial before using sniper!",Color3.fromRGB(255,140,0))
        task.delay(4,function() TutWarn.Visible=false end)
        return
    end
    TutWarn.Visible=false
    if partCount>=MAX_PARTS then return end
    word=word:match("^%s*(.-)%s*$") if word=="" then return end
    submitLoop=false task.wait(0.1)
    partCount+=1 builtCode=builtCode..word
    updateUI() CodeVal.Text=builtCode
    showCodeBanner(word,partCount)
    addLog("["..partCount.."] +"..word.."  →  "..builtCode,Color3.fromRGB(255,210,45))
    local snapCode=builtCode
    task.spawn(function()
        trySubmit(snapCode)
        addLog("⚡ "..snapCode,Color3.fromRGB(0,245,150))
        Dot.BackgroundColor3=Color3.fromRGB(0,205,90)
        StatTxt.Text="SNIPING — waiting next word..."
        startFastLoop(snapCode)
    end)
    if partCount>=MAX_PARTS then
        submitLoop=false enabled=false TBtn.Text="▶  ENABLE"
        Dot.BackgroundColor3=Color3.fromRGB(170,90,0) StatTxt.Text="DONE  —  Max parts hit"
        addLog("⛔  Max parts",Color3.fromRGB(170,50,50))
    end
end

-- ============================================
-- TOP NOTIFICATION HOOK (Sammy's real UI)
-- ============================================
task.spawn(function()
    local pg=LocalPlayer.PlayerGui
    local topNotif=pg:WaitForChild("TopNotification",15)
    if not topNotif then
        addLog("⚠️  TopNotification not found — may need tutorial",Color3.fromRGB(255,140,0))
        return
    end
    local inner=topNotif:WaitForChild("TopNotification",5)
    if not inner then return end
    addLog("✅  Hooked Sammy's announcement UI",Color3.fromRGB(0,205,85))
    inner.ChildAdded:Connect(function(child)
        task.wait(0.15)
        local function findText(parent)
            for _,v in ipairs(parent:GetDescendants()) do
                if v:IsA("TextLabel") and v.Text~="" and v.Text~=" " then
                    return v.Text
                end
            end
            return nil
        end
        local txt=findText(child)
        if txt then
            addLog("📢 TopNotif: "..txt,Color3.fromRGB(100,150,255))
            handleWord(txt)
        end
    end)
end)

-- Also keep TextChatService as backup
game:GetService("TextChatService").MessageReceived:Connect(function(msg)
    if not enabled then return end
    local src=msg.TextSource if not src then return end
    local pl=Players:GetPlayerByUserId(src.UserId) if not pl then return end
    if pl.Name~="SpyderSammy" and pl.DisplayName~="SpyderSammy" then return end
    handleWord(msg.Text)
end)

FB.MouseButton1Click:Connect(function()
    local w=FI.Text:match("^%s*(.-)%s*$") if w=="" then addLog("⚠  Enter a word!",Color3.fromRGB(255,165,0)) return end
    FI.Text="" addLog("📢 Fake: "..w,Color3.fromRGB(150,80,255)) handleWord(w)
end)
TBtn.MouseButton1Click:Connect(function()
    enabled=not enabled
    if enabled then
        if not hasDoneTutorial() then
            enabled=false TutWarn.Visible=true
            addLog("⚠️  Complete tutorial first!",Color3.fromRGB(255,140,0))
            task.delay(4,function() TutWarn.Visible=false end) return
        end
        Dot.BackgroundColor3=Color3.fromRGB(0,205,90) StatTxt.Text="ONLINE  —  Listening..." TBtn.Text="⏹  DISABLE"
        addLog("🟢  Sniper ON — watching TopNotification",Color3.fromRGB(0,205,85))
    else
        submitLoop=false Dot.BackgroundColor3=Color3.fromRGB(205,40,40) StatTxt.Text="OFFLINE  —  Paused" TBtn.Text="▶  ENABLE"
        addLog("🔴  Paused",Color3.fromRGB(205,40,40))
    end
end)
RBtn.MouseButton1Click:Connect(function()
    submitLoop=false builtCode="" partCount=0 updateUI() CodeVal.Text="—"
    StatTxt.Text="OFFLINE  —  Waiting" Dot.BackgroundColor3=Color3.fromRGB(205,40,40)
    addLog("↺  Reset",Color3.fromRGB(255,155,20))
end)
CBtn.MouseButton1Click:Connect(function() for _,v in ipairs(LS:GetChildren()) do if v:IsA("Frame") then v:Destroy() end end li=0 end)
BClose.MouseButton1Click:Connect(function() submitLoop=false TweenService:Create(Main,TweenInfo.new(0.18,Enum.EasingStyle.Quad),{Size=UDim2.new(0,W,0,0)}):Play() task.delay(0.2,function() SG:Destroy() end) end)
BMin.MouseButton1Click:Connect(function() TweenService:Create(Main,TweenInfo.new(0.18,Enum.EasingStyle.Quad),{Size=UDim2.new(0,W,0,0)}):Play() task.delay(0.16,function() Main.Visible=false Pill.Visible=true end) end)
Pill.MouseButton1Click:Connect(function() Main.Visible=true Pill.Visible=false Main.Size=UDim2.new(0,W,0,0) TweenService:Create(Main,TweenInfo.new(0.28,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Size=UDim2.new(0,W,0,H)}):Play() end)
BFocus.MouseButton1Click:Connect(function() TweenService:Create(Main,TweenInfo.new(0.3,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Position=UDim2.new(1,-W-16,0.5,-H/2)}):Play() end)

setTab("sniper")
Main.Size=UDim2.new(0,W,0,0)
TweenService:Create(Main,TweenInfo.new(0.4,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Size=UDim2.new(0,W,0,H)}):Play()
addLog("💡  Open Codes GUI, then hit ENABLE",Color3.fromRGB(90,105,255))
addLog("🧠  Spawn notifier ready — toggle rarities in Notifier tab",Color3.fromRGB(255,175,0))
print("✅ SAB Sniper v9.4 loaded!")
