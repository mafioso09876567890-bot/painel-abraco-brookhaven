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
-- Movimento inspirado em exemplos publicos de sofa para Brookhaven.
-- Nao e uma copia do Dark Hub: seu codigo e ofuscado.
local sofaEmUso = false
local sofaCancelar = false
addcmd('pararsofa', {}, function()
 if sofaEmUso then sofaCancelar = true; notify('Sofa','Parando tentativa...') else notify('Sofa','Nenhuma tentativa em andamento.') end
end)
addcmd('sofavoid', {}, function(args, speaker)
 if sofaEmUso then notify('Sofa','Ja existe uma tentativa em andamento. Use ;pararsofa para cancelar.') return end
 if not args[1] then notify('Sofa','Use ;sofavoid nomeDoJogador') return end
 local nome = getPlayer(args[1], speaker)[1]
 local alvo = nome and Players:FindFirstChild(nome)
 if not alvo or alvo == speaker then notify('Sofa','Escolha outro jogador valido.') return end
 local char = speaker.Character
 local root = char and char:FindFirstChild('HumanoidRootPart')
 local hum = char and char:FindFirstChildOfClass('Humanoid')
 local bolsa = speaker:FindFirstChildOfClass('Backpack')
 if not root or not hum or hum.Health<=0 or not bolsa then notify('Sofa','Personagem ou mochila indisponivel.') return end
 local original = root.CFrame
 local sentadoAtivo = hum:GetStateEnabled(Enum.HumanoidStateType.Seated)
 local tool, seat1, seat2, estado1, estado2
 sofaEmUso=true; sofaCancelar=false
 local function voltar()
  if speaker.Character==char and root.Parent and hum.Health>0 then
   if hum.SeatPart then hum.Sit=false; hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
   root.AssemblyLinearVelocity=Vector3.new(0,0,0)
   root.AssemblyAngularVelocity=Vector3.new(0,0,0)
   root.CFrame=original
  end
 end
 local ok, erro = pcall(function()
  tool=bolsa:FindFirstChild('Couch') or char:FindFirstChild('Couch')
  if not tool then
   local re=game:GetService('ReplicatedStorage'):FindFirstChild('RE')
   local remoto=re and re:FindFirstChild('1Too1l')
   if not remoto or not remoto:IsA('RemoteFunction') then error('Nao consegui pedir o sofa.') end
   task.spawn(function() pcall(function() remoto:InvokeServer('PickingTools','Couch') end) end)
   local limite=os.clock()+5
   repeat tool=bolsa:FindFirstChild('Couch') or char:FindFirstChild('Couch'); if not tool then task.wait(.1) end until tool or sofaCancelar or os.clock()>limite
  end
  if sofaCancelar then error('Tentativa cancelada.') end
  if not tool then error('O sofa nao apareceu.') end
  seat1=tool:FindFirstChild('Seat1'); seat2=tool:FindFirstChild('Seat2')
  if not seat1 or not seat2 or not seat1:IsA('Seat') or not seat2:IsA('Seat') then error('Assentos do sofa indisponiveis.') end
  estado1,estado2=seat1.Disabled,seat2.Disabled
  seat1.Disabled=false; seat2.Disabled=false
  if hum.SeatPart then hum.Sit=false; hum:ChangeState(Enum.HumanoidStateType.GettingUp); task.wait(.2) end
  hum:SetStateEnabled(Enum.HumanoidStateType.Seated,false)
  hum:EquipTool(tool)
  task.wait(.2)
  if tool.Parent~=char then error('Nao consegui equipar o sofa.') end
  notify('Sofa','Girando perto do jogador. Use ;pararsofa para cancelar.')
  local prazo=os.clock()+12
  local entrou=false
  while os.clock()<prazo and not sofaCancelar do
   if speaker.Character~=char or not root.Parent or hum.Health<=0 then error('Seu personagem ficou indisponivel.') end
   local tc=alvo.Character
   local tr=tc and tc:FindFirstChild('HumanoidRootPart')
   local th=tc and tc:FindFirstChildOfClass('Humanoid')
   if not tr or not th or th.Health<=0 or alvo.Parent~=Players then error('Jogador indisponivel.') end
   if th.SeatPart and th.SeatPart:IsDescendantOf(tool) then entrou=true; break end
   if tool.Parent~=char then error('O sofa saiu da sua mao.') end
   if tr.Position.Y<workspace.FallenPartsDestroyHeight+80 then error('Jogador perto do void; tentativa cancelada por seguranca.') end
   local angle=os.clock()*9
   local pos=tr.Position+Vector3.new(math.cos(angle)*2.2,1,math.sin(angle)*2.2)
   root.AssemblyLinearVelocity=Vector3.new(0,0,0)
   root.AssemblyAngularVelocity=Vector3.new(0,0,0)
   root.CFrame=CFrame.new(pos,Vector3.new(tr.Position.X,pos.Y,tr.Position.Z))
   task.wait(.05)
  end
  if sofaCancelar then error('Tentativa cancelada.') end
  if not entrou then error('Nao consegui confirmar que o jogador sentou.') end
  -- Solta o sofa e volta primeiro; nao leva o proprio personagem ao void.
  hum:UnequipTools()
  task.wait(.1)
  if tool.Parent~=workspace then tool.Parent=workspace end
  voltar()
  task.wait(.1)
  local targetHum=alvo.Character and alvo.Character:FindFirstChildOfClass('Humanoid')
  if not targetHum or not targetHum.SeatPart or not targetHum.SeatPart:IsDescendantOf(tool) then error('O jogador saiu do sofa ao soltar; nao enviei ao void.') end
  if not seat1.Parent or not seat2.Parent or seat1.AssemblyRootPart==root.AssemblyRootPart or seat2.AssemblyRootPart==root.AssemblyRootPart then error('Sofa preso a voce; envio cancelado.') end
  local y=workspace.FallenPartsDestroyHeight-30
  local handle=tool:FindFirstChild('Handle')
  if handle and handle:IsA('BasePart') then handle.CFrame=CFrame.new(9999,y,9999)
  else seat1.CFrame=CFrame.new(9999,y,9999); seat2.CFrame=CFrame.new(9999,y,9999) end
  notify('Sofa','Tentativa enviada; resultado no servidor nao confirmado.')
 end)
 pcall(function()
  if seat1 and estado1~=nil and seat1.Parent then seat1.Disabled=estado1 end
  if seat2 and estado2~=nil and seat2.Parent then seat2.Disabled=estado2 end
  if tool and tool.Parent==char then hum:UnequipTools() end
  hum:SetStateEnabled(Enum.HumanoidStateType.Seated,sentadoAtivo)
  voltar()
 end)
 sofaEmUso=false
 if not ok then notify('Sofa',tostring(erro)) end
end)
addcmdtext('sofavoid [jogador]', 'sofavoid', 'Gira com sofa e tenta enviar o jogador ao void. Use ;sofavoid nome.')
addcmdtext('pararsofa', 'pararsofa', 'Cancela a tentativa de sofa e tenta voltar ao lugar inicial.')
]====]
local marker = 'addcmd("goto", {"to"}, function(args, speaker)'
local pos = patched:find(marker, 1, true)
assert(pos, 'Versao do Infinite Yield incompativel com comando sofa')
patched = patched:sub(1,pos-1) .. sofaCmd .. '\n' .. patched:sub(pos)
local fn,err=loadstring(patched); assert(fn,err); fn()
