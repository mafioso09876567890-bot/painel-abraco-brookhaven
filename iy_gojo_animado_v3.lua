local img = game:HttpGet('https://raw.githubusercontent.com/mafioso09876567890-bot/painel-abraco-brookhaven/main/iy_roxo_img_20261211_1.txt') .. game:HttpGet('https://raw.githubusercontent.com/mafioso09876567890-bot/painel-abraco-brookhaven/main/iy_roxo_img_20261211_2.txt') .. game:HttpGet('https://raw.githubusercontent.com/mafioso09876567890-bot/painel-abraco-brookhaven/main/iy_roxo_img_20261211_3.txt') .. game:HttpGet('https://raw.githubusercontent.com/mafioso09876567890-bot/painel-abraco-brookhaven/main/iy_roxo_img_20261211_4.txt')
local chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
local lookup = {}; for i=1,#chars do lookup[chars:sub(i,i)]=i-1 end
local output = {}
for i=1,#img,4 do
 local a,b,c,d=img:sub(i,i),img:sub(i+1,i+1),img:sub(i+2,i+2),img:sub(i+3,i+3)
 local n=(lookup[a] or 0)*262144+(lookup[b] or 0)*4096+(lookup[c] or 0)*64+(lookup[d] or 0)
 output[#output+1]=string.char(math.floor(n/65536)%256)
 if c~='=' then output[#output+1]=string.char(math.floor(n/256)%256) end
 if d~='=' then output[#output+1]=string.char(n%256) end
end
local imageAsset
local assetfn = getcustomasset or getsynasset
if type(writefile)=='function' and type(assetfn)=='function' then
 local ok,res=pcall(function() writefile('iy_roxo_gojo.jpg',table.concat(output)); return assetfn('iy_roxo_gojo.jpg') end)
 if ok then imageAsset=res else warn('Nao foi possivel carregar a imagem: '..tostring(res)) end
else warn('Seu executor nao suporta imagem local no painel') end
getgenv().IY_ROXO_IMAGEM = imageAsset
local source = game:HttpGet('https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source')
local insert = [=[
currentShade1=Color3.fromRGB(60,20,95)
currentShade2=Color3.fromRGB(90,35,135)
currentShade3=Color3.fromRGB(125,60,175)
for _,t in ipairs({shade1,shade2,shade3}) do
 for _,v in pairs(t) do
  if v:IsA('GuiObject') and v.BackgroundTransparency<1 then v.BackgroundTransparency=0.4 end
 end
end
local imgid=getgenv().IY_ROXO_IMAGEM
if imgid then
 for _,v in ipairs(Holder:GetDescendants()) do
  if v:IsA('GuiObject') then v.ZIndex=v.ZIndex+2 end
 end
 local clip=Instance.new('Frame')
 clip.Name='RecorteDoGojo'; clip.BackgroundTransparency=1
 clip.Size=UDim2.fromScale(1,1); clip.ClipsDescendants=true
 clip.ZIndex=11; clip.Parent=Holder
 local back=Instance.new('ImageLabel')
 back.Name='ImagemRoxa'; back.BackgroundTransparency=1
 back.AnchorPoint=Vector2.new(0.5,0.5); back.Position=UDim2.fromScale(0.5,0.5)
 back.Size=UDim2.fromScale(1,1); back.Image=imgid
 back.ImageTransparency=0.32; back.ScaleType=Enum.ScaleType.Crop
 back.ZIndex=11; back.Parent=clip
 local imagemTween=game:GetService('TweenService'):Create(back,TweenInfo.new(4,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Size=UDim2.fromScale(1.12,1.12),Position=UDim2.fromScale(0.48,0.5)})
 imagemTween:Play()
 clip.Destroying:Connect(function() imagemTween:Cancel() end)
end
local contorno=Instance.new('UIStroke')
contorno.Name='BrilhoRoxo'; contorno.Color=Color3.fromRGB(135,65,200)
contorno.Thickness=1; contorno.Transparency=0.25; contorno.Parent=Holder
local brilhoTween=game:GetService('TweenService'):Create(contorno,TweenInfo.new(1.6,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Color=Color3.fromRGB(220,145,255),Thickness=2.5,Transparency=0.05})
brilhoTween:Play()
Holder.Destroying:Connect(function() brilhoTween:Cancel() end)
updateColors(currentShade1,shade1)
]=]
local patched,count=source:gsub('updateColors%(currentShade1,shade1%)',function() return insert end,1)
assert(count==1,'Versao do Infinite Yield incompativel com este painel')

local sofaCmd = [====[
local sofaEmUso = false
addcmd('sofavoid', {}, function(args, speaker)
 if sofaEmUso then notify('Sofa','Ja existe uma tentativa em andamento.') return end
 if not args[1] then notify('Sofa','Use ;sofavoid nomeDoJogador') return end
 local nome = getPlayer(args[1], speaker)[1]
 local alvo = nome and Players:FindFirstChild(nome)
 if not alvo or alvo == speaker then notify('Sofa','Escolha outro jogador valido.') return end
 local char = speaker.Character
 local root = char and char:FindFirstChild('HumanoidRootPart')
 local hum = char and char:FindFirstChildOfClass('Humanoid')
 local bolsa = speaker:FindFirstChildOfClass('Backpack')
 if not root or not hum or hum.Health <= 0 or not bolsa then notify('Sofa','Personagem ou mochila indisponivel.') return end
 local original = root.CFrame
 sofaEmUso = true
 local tool, seat1, seat2, estado1, estado2
 local ok, erro = pcall(function()
  tool = bolsa:FindFirstChild('Couch') or char:FindFirstChild('Couch')
  if not tool then
   local re = game:GetService('ReplicatedStorage'):FindFirstChild('RE')
   local remoto = re and re:FindFirstChild('1Too1l')
   if not remoto or not remoto:IsA('RemoteFunction') then error('Nao consegui pedir o sofa.') end
   task.spawn(function() pcall(function() remoto:InvokeServer('PickingTools','Couch') end) end)
   local limite = os.clock()+5
   repeat tool = bolsa:FindFirstChild('Couch') or char:FindFirstChild('Couch') if not tool then task.wait(.1) end until tool or os.clock()>limite
  end
  if not tool then error('O sofa nao apareceu.') end
  seat1,seat2 = tool:FindFirstChild('Seat1'),tool:FindFirstChild('Seat2')
  if not seat1 or not seat2 or not seat1:IsA('Seat') or not seat2:IsA('Seat') then error('Assentos do sofa indisponiveis.') end
  estado1,estado2 = seat1.Disabled,seat2.Disabled
  seat1.Disabled=false seat2.Disabled=false
  hum:EquipTool(tool)
  task.wait(.15)
  -- Evita mover o proprio personagem junto com o sofa preso a ele.
  if seat1.AssemblyRootPart == root.AssemblyRootPart or seat2.AssemblyRootPart == root.AssemblyRootPart then
   hum:UnequipTools()
   task.wait(.15)
  end
  if not tool.Parent or seat1.AssemblyRootPart == root.AssemblyRootPart or seat2.AssemblyRootPart == root.AssemblyRootPart then error('Sofa preso ao seu personagem; tentativa cancelada para nao arrastar voce.') end
  notify('Sofa','Tentando colocar o jogador no sofa...')
  local prazo = os.clock()+12
  local entrou=false
  while os.clock()<prazo and tool.Parent and root.Parent and hum.Health>0 do
   if root.Position.Y < original.Position.Y-20 then error('Movimento inseguro; tentativa cancelada.') end
   if seat1.AssemblyRootPart == root.AssemblyRootPart or seat2.AssemblyRootPart == root.AssemblyRootPart then error('Sofa preso ao seu personagem; tentativa cancelada.') end
   local tc=alvo.Character
   local tr=tc and tc:FindFirstChild('HumanoidRootPart')
   local th=tc and tc:FindFirstChildOfClass('Humanoid')
   if not tr or not th or th.Health<=0 then error('Jogador indisponivel.') end
   if th.SeatPart and th.SeatPart:IsDescendantOf(tool) then entrou=true break end
   seat1.CFrame=tr.CFrame*CFrame.new(-2,1,0)
   task.wait(.1)
  end
  if not entrou then error('Nao consegui confirmar que o jogador sentou.') end
  if seat1.AssemblyRootPart == root.AssemblyRootPart or seat2.AssemblyRootPart == root.AssemblyRootPart then error('Sofa preso a voce; envio cancelado.') end
  local y=workspace.FallenPartsDestroyHeight-30
  seat1.CFrame=CFrame.new(9999,y,9999)
  seat2.CFrame=CFrame.new(9999,y,9999)
  task.wait(.1)
  notify('Sofa','Tentativa enviada; resultado nao confirmado.')
 end)
 pcall(function()
  if seat1 and estado1~=nil then seat1.Disabled=estado1 end
  if seat2 and estado2~=nil then seat2.Disabled=estado2 end
  if tool and tool.Parent==char then hum:UnequipTools() end
  if speaker.Character==char and root.Parent and hum.Health>0 then
   root.AssemblyLinearVelocity=Vector3.new(0,0,0)
   root.AssemblyAngularVelocity=Vector3.new(0,0,0)
   root.CFrame=original
  end
 end)
 sofaEmUso=false
 if not ok then notify('Sofa',tostring(erro)) end
end)
addcmdtext('sofavoid [jogador]', 'sofavoid', 'Use ;sofavoid nome para tentar levar o jogador ao void e voltar.')

]====]
local marker = 'addcmd("goto", {"to"}, function(args, speaker)'
local pos = patched:find(marker, 1, true)
assert(pos, 'Versao do Infinite Yield incompativel com comando sofa')
patched = patched:sub(1,pos-1) .. sofaCmd .. '\n' .. patched:sub(pos)
local fn,err=loadstring(patched); assert(fn,err); fn()
