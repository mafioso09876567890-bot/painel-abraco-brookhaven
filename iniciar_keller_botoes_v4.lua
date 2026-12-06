-- Entrada do Keller Hub. Esta verificacao local nao protege o codigo publicado.
local p=game:GetService("Players").LocalPlayer
local pg=p:WaitForChild("PlayerGui")
for _,nome in ipairs({"KellerKeyGui","KellerVisualVazio"}) do local old=pg:FindFirstChild(nome) if old then old:Destroy() end end
local gui=Instance.new("ScreenGui") gui.Name="KellerKeyGui" gui.ResetOnSpawn=false gui.DisplayOrder=1500 gui.Parent=pg
local function canto(o) local c=Instance.new("UICorner") c.CornerRadius=UDim.new(0,7) c.Parent=o end
local janela=Instance.new("Frame") janela.Name="Key" janela.Size=UDim2.fromOffset(300,180) janela.AnchorPoint=Vector2.new(.5,.5) janela.Position=UDim2.fromScale(.5,.5) janela.BackgroundColor3=Color3.fromRGB(20,21,25) janela.BackgroundTransparency=.2 janela.BorderSizePixel=0 janela.Parent=gui canto(janela)
local scale=Instance.new("UIScale") scale.Parent=janela local camera=workspace.CurrentCamera if camera then scale.Scale=math.min(1,camera.ViewportSize.X/320,camera.ViewportSize.Y/200) end
local titulo=Instance.new("TextLabel") titulo.Size=UDim2.new(1,-20,0,35) titulo.Position=UDim2.fromOffset(10,5) titulo.BackgroundTransparency=1 titulo.Text="KELLER HUB | KEY" titulo.Font=Enum.Font.GothamBold titulo.TextSize=15 titulo.TextColor3=Color3.new(1,1,1) titulo.Parent=janela
local caixa=Instance.new("TextBox") caixa.Size=UDim2.new(1,-30,0,38) caixa.Position=UDim2.fromOffset(15,48) caixa.BackgroundColor3=Color3.fromRGB(40,42,48) caixa.TextColor3=Color3.new(1,1,1) caixa.PlaceholderText="Digite a key" caixa.Text="" caixa.ClearTextOnFocus=false caixa.Font=Enum.Font.Gotham caixa.TextSize=15 caixa.Parent=janela canto(caixa)
local abrir=Instance.new("TextButton") abrir.Size=UDim2.new(1,-30,0,35) abrir.Position=UDim2.fromOffset(15,95) abrir.BackgroundColor3=Color3.fromRGB(60,64,73) abrir.Text="ENTRAR" abrir.Font=Enum.Font.GothamBold abrir.TextSize=14 abrir.TextColor3=Color3.new(1,1,1) abrir.Parent=janela canto(abrir)
local aviso=Instance.new("TextLabel") aviso.Size=UDim2.new(1,-20,0,27) aviso.Position=UDim2.fromOffset(10,140) aviso.BackgroundTransparency=1 aviso.Text="" aviso.Font=Enum.Font.Gotham aviso.TextSize=12 aviso.TextColor3=Color3.fromRGB(240,190,190) aviso.Parent=janela
-- Som local nos botoes da key e do painel.
local soundService=game:GetService("SoundService")
local oldSound=soundService:FindFirstChild("KellerClique") if oldSound then oldSound:Destroy() end
local clique=Instance.new("Sound") clique.Name="KellerClique" clique.SoundId="rbxassetid://6042053626" clique.Volume=0.5 clique.Parent=soundService
local function tocarClique() if clique.Parent then clique.TimePosition=0 clique:Play() end end
abrir.Activated:Connect(tocarClique)
local function ligarSom(painel)
 local function ligarBotao(botao)
  if botao:IsA("GuiButton") then botao.Activated:Connect(tocarClique) end
 end
 painel.DescendantAdded:Connect(ligarBotao)
 for _,item in ipairs(painel:GetDescendants()) do ligarBotao(item) end
 painel.Destroying:Connect(function() if clique.Parent then clique:Destroy() end end)
end
-- Botao de reset comum na aba PLAYER.
local function adicionarReset(painel)
 local pagina=painel:FindFirstChild("PLAYER",true)
 if not pagina or not pagina:IsA("ScrollingFrame") then return end
 local b=Instance.new("TextButton") b.Name="ResetPlayer" b.Size=UDim2.new(1,-8,0,32) b.LayoutOrder=1000 b.BackgroundColor3=Color3.fromRGB(48,50,56) b.BackgroundTransparency=0.28 b.TextColor3=Color3.new(1,1,1) b.Text="RESET" b.TextSize=12 b.Font=Enum.Font.GothamMedium b.Parent=pagina canto(b)
 b.Activated:Connect(function()
  local personagem=p.Character local h=personagem and personagem:FindFirstChildOfClass("Humanoid")
  if h then h.Health=0 else b.Text="PERSONAGEM INDISPONIVEL" end
 end)
 local anim=b:Clone() anim.Name="ResetComAnimacao" anim.LayoutOrder=1001 anim.Text="RESET COM ANIMACAO" anim.Parent=pagina
 local fazendo=false
 anim.Activated:Connect(function()
  if fazendo then return end
  local personagem=p.Character local h=personagem and personagem:FindFirstChildOfClass("Humanoid")
  if not personagem or not h or h.Health<=0 then anim.Text="PERSONAGEM INDISPONIVEL" return end
  fazendo=true anim.Text="DESAPARECENDO..."
  local itens={}
  for _,obj in ipairs(personagem:GetDescendants()) do
   if obj:IsA("BasePart") then
    table.insert(itens,{obj=obj,prop="LocalTransparencyModifier",valor=obj.LocalTransparencyModifier})
   elseif obj:IsA("Decal") then
    table.insert(itens,{obj=obj,prop="Transparency",valor=obj.Transparency})
   end
  end
  local function restaurar()
   for _,item in ipairs(itens) do
    if item.obj.Parent then pcall(function() item.obj[item.prop]=item.valor end) end
   end
  end
  local finalizado=true
  for passo=1,20 do
   if not painel.Parent or p.Character~=personagem or not h.Parent or h.Health<=0 then finalizado=false break end
   local alpha=passo/20
   for _,item in ipairs(itens) do
    if item.obj.Parent then pcall(function() item.obj[item.prop]=item.valor+(1-item.valor)*alpha end) end
   end
   task.wait(0.05)
  end
  if finalizado and painel.Parent and p.Character==personagem and h.Parent and h.Health>0 then
   h.Health=0
   task.wait(1)
  end
  restaurar()
  fazendo=false
  if anim.Parent then anim.Text="RESET COM ANIMACAO" end
 end)
end
-- Aba BOTOES com criador de botao flutuante para o Fly GUI v4.
local function adicionarBotoes(tela)
 local playerPagina=tela:FindFirstChild("PLAYER",true)
 local trollPagina=tela:FindFirstChild("TROLL",true)
 if not playerPagina or not trollPagina then return end
 local lateral
 for _,obj in ipairs(tela:GetDescendants()) do
  if obj:IsA("TextButton") and obj.Text=="PLAYER" and obj.Parent and obj.Parent:IsA("Frame") then lateral=obj.Parent break end
 end
 if not lateral then return end
 local aba=Instance.new("TextButton") aba.Name="AbaBotoes" aba.Text="BOTOES" aba.Font=Enum.Font.GothamMedium aba.TextSize=13 aba.TextColor3=Color3.fromRGB(235,235,235) aba.BackgroundColor3=Color3.fromRGB(50,52,58) aba.BackgroundTransparency=0.25 aba.BorderSizePixel=0 aba.Size=UDim2.new(1,-12,0,34) aba.Position=UDim2.fromOffset(6,88) aba.Parent=lateral canto(aba)
 local pagina=Instance.new("ScrollingFrame") pagina.Name="BOTOES" pagina.Size=playerPagina.Size pagina.Position=playerPagina.Position pagina.BackgroundTransparency=1 pagina.BorderSizePixel=0 pagina.ScrollBarThickness=3 pagina.AutomaticCanvasSize=Enum.AutomaticSize.Y pagina.CanvasSize=UDim2.fromOffset(0,0) pagina.Visible=false pagina.Parent=playerPagina.Parent
 local layout=Instance.new("UIGridLayout") layout.CellSize=UDim2.fromOffset(85,85) layout.CellPadding=UDim2.fromOffset(8,8) layout.SortOrder=Enum.SortOrder.LayoutOrder layout.Parent=pagina
 for _,v in ipairs(lateral:GetChildren()) do
  if v:IsA("TextButton") and (v.Text=="PLAYER" or v.Text=="TROLL") then v.Activated:Connect(function() pagina.Visible=false end) end
 end
 aba.Activated:Connect(function() playerPagina.Visible=false trollPagina.Visible=false pagina.Visible=true end)
 local add=Instance.new("TextButton") add.Name="BotaoFlyV4" add.Text="FLY V4" add.Font=Enum.Font.GothamBold add.TextSize=14 add.TextColor3=Color3.new(1,1,1) add.BackgroundColor3=Color3.fromRGB(50,52,58) add.BackgroundTransparency=0.18 add.BorderSizePixel=0 add.Parent=pagina
 local round=Instance.new("UICorner") round.CornerRadius=UDim.new(1,0) round.Parent=add
 local fly, flutuante, monitor
 local function desligar()
  if monitor then monitor:Disconnect() monitor=nil end
  if fly then pcall(function() fly:Destroy() end) fly=nil end
  if flutuante then flutuante:Destroy() flutuante=nil end
  if add.Parent then add.Text="FLY V4" end
 end
 add.Activated:Connect(function()
  if flutuante then desligar() return end
  add.Text="ABRINDO..."
  local ok,res=pcall(function()
   local source=game:HttpGet("https://raw.githubusercontent.com/Ericberpa/fly-gui/c4f4b3d47996a74d5c7db0c74c92394a0a579857/fly.lua")
   local f,err=loadstring(source) if not f then error(err) end return f()
  end)
  if not ok or not res then add.Text="ERRO FLY" if not ok then warn("Fly V4: "..tostring(res)) end return end
  fly=res
  flutuante=Instance.new("TextButton") flutuante.Name="FlyV4Flutuante" flutuante.Size=UDim2.fromOffset(64,64) flutuante.Position=UDim2.new(1,-75,0.5,-32) flutuante.BackgroundColor3=Color3.fromRGB(48,50,56) flutuante.TextColor3=Color3.new(1,1,1) flutuante.Font=Enum.Font.GothamBold flutuante.TextSize=12 flutuante.Text="FLY V4\nOFF" flutuante.BorderSizePixel=0 flutuante.Parent=tela
  local c=Instance.new("UICorner") c.CornerRadius=UDim.new(1,0) c.Parent=flutuante
  add.Text="REMOVER"
  flutuante.Activated:Connect(function() if fly then pcall(function() fly:Toggle() end) end end)
  local intervalo=0
  monitor=game:GetService("RunService").Heartbeat:Connect(function(dt)
   intervalo=intervalo+dt if intervalo<0.25 then return end intervalo=0
   if not fly or not flutuante then return end
   local certo,state=pcall(function() return fly:GetState() end)
   if not certo or state.Destroyed then desligar() return end
   flutuante.Text=state.Flying and "FLY V4\nON" or "FLY V4\nOFF"
   flutuante.BackgroundColor3=state.Flying and Color3.fromRGB(40,100,140) or Color3.fromRGB(48,50,56)
  end)
 end)
 tela.Destroying:Connect(desligar)
end
local ocupado=false
local function conferir(t) local v=5381 for i=1,#t do v=(v*33+string.byte(t,i))%4294967296 end return v==404255402 end
abrir.Activated:Connect(function()
 if ocupado then return end
 if not conferir(caixa.Text) then aviso.Text="Key incorreta" return end
 ocupado=true abrir.Text="ABRINDO..." aviso.Text=""
 local ok,erro=pcall(function()
  local fonte=game:HttpGet("https://raw.githubusercontent.com/mafioso09876567890-bot/painel-abraco-brookhaven/9143eba596540e256b6d5c15f61a27e55ca2a324/iniciar_keller_troll.lua")
  local executar,problema=loadstring(fonte) if not executar then error(problema) end executar()
 end)
 if ok then local painel=pg:FindFirstChild("KellerVisualVazio") if painel then ligarSom(painel) adicionarReset(painel) adicionarBotoes(painel) end gui:Destroy() else ocupado=false abrir.Text="ENTRAR" aviso.Text="Nao foi possivel abrir. Tente de novo." warn("Keller Hub: "..tostring(erro)) end
end)
