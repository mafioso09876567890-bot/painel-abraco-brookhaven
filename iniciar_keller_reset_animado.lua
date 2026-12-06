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
 if ok then local painel=pg:FindFirstChild("KellerVisualVazio") if painel then ligarSom(painel) adicionarReset(painel) end gui:Destroy() else ocupado=false abrir.Text="ENTRAR" aviso.Text="Nao foi possivel abrir. Tente de novo." warn("Keller Hub: "..tostring(erro)) end
end)
