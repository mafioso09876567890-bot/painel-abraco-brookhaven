-- Painel independente R15: emote por tras e abraco pela frente
local Players = game:GetService('Players')
local RunService = game:GetService('RunService')
local UIS = game:GetService('UserInputService')
local me = Players.LocalPlayer
local pg = me:WaitForChild('PlayerGui')
local previous = pg:FindFirstChild('KekoAbracoR15')
if previous then previous:Destroy() end
local gui = Instance.new('ScreenGui')
gui.Name = 'KekoAbracoR15'
gui.ResetOnSpawn = false
gui.Parent = pg
local function make(class, parent, props)
 local o = Instance.new(class)
 for k,v in pairs(props) do o[k] = v end
 o.Parent = parent
 return o
end
local function corner(o,n)
 make('UICorner',o,{CornerRadius=UDim.new(0,n or 8)})
end
local bg=Color3.fromRGB(26,28,43)
local accent=Color3.fromRGB(126,84,215)
local white=Color3.fromRGB(255,255,255)
local panel=make('Frame',gui,{Name='Painel',Size=UDim2.fromOffset(230,235),Position=UDim2.new(.5,-115,.5,-118),BackgroundColor3=bg,BorderSizePixel=0,Active=true})
corner(panel,10)
local title=make('TextLabel',panel,{Size=UDim2.new(1,-40,0,34),Position=UDim2.fromOffset(8,0),BackgroundTransparency=1,Text='ABRACO R15',TextColor3=white,Font=Enum.Font.GothamBold,TextSize=15,TextXAlignment=Enum.TextXAlignment.Left,Active=true})
local close=make('TextButton',panel,{Size=UDim2.fromOffset(32,28),Position=UDim2.new(1,-36,0,3),BackgroundColor3=accent,Text='-',TextColor3=white,Font=Enum.Font.GothamBold,TextSize=22,AutoButtonColor=true}) corner(close)
local open=make('TextButton',gui,{Name='Abrir',Size=UDim2.fromOffset(66,42),Position=UDim2.new(0,12,.5,-21),BackgroundColor3=accent,Text='ABRIR',TextColor3=white,Font=Enum.Font.GothamBold,TextSize=12,Visible=false,Active=true}) corner(open,18)
local function drag(handle,object)
 local moving,start,initial,held
 handle.InputBegan:Connect(function(i)
  if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
   moving=true start=i.Position initial=object.Position held=i
   i.Changed:Connect(function() if i.UserInputState==Enum.UserInputState.End then moving=false end end)
  end
 end)
 UIS.InputChanged:Connect(function(i)
  if moving and (i==held or (held.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement)) then
   local d=i.Position-start
   object.Position=UDim2.new(initial.X.Scale,initial.X.Offset+d.X,initial.Y.Scale,initial.Y.Offset+d.Y)
  end
 end)
end
drag(title,panel)
drag(open,open)
close.MouseButton1Click:Connect(function() panel.Visible=false open.Visible=true end)
open.MouseButton1Click:Connect(function() open.Visible=false panel.Visible=true end)
local login=make('Frame',panel,{Position=UDim2.fromOffset(8,38),Size=UDim2.fromOffset(214,188),BackgroundTransparency=1})
local body=make('Frame',panel,{Position=UDim2.fromOffset(8,38),Size=UDim2.fromOffset(214,188),BackgroundTransparency=1,Visible=false})
local function box(parent,placeholder,y)
 local b=make('TextBox',parent,{Size=UDim2.fromOffset(214,34),Position=UDim2.fromOffset(0,y),BackgroundColor3=Color3.fromRGB(48,51,70),TextColor3=white,PlaceholderColor3=Color3.fromRGB(185,185,196),PlaceholderText=placeholder,Text='',ClearTextOnFocus=false,Font=Enum.Font.Gotham,TextSize=13}) corner(b) return b
end
local function button(parent,text,y)
 local b=make('TextButton',parent,{Size=UDim2.fromOffset(214,34),Position=UDim2.fromOffset(0,y),BackgroundColor3=accent,TextColor3=white,Text=text,Font=Enum.Font.GothamBold,TextSize=13,AutoButtonColor=true}) corner(b) return b
end
local key=box(login,'Digite a key',20)
local enter=button(login,'ENTRAR',62)
local loginStatus=make('TextLabel',login,{Size=UDim2.fromOffset(214,32),Position=UDim2.fromOffset(0,104),BackgroundTransparency=1,Text='',TextColor3=white,Font=Enum.Font.Gotham,TextSize=12})
enter.MouseButton1Click:Connect(function()
 if key.Text:lower():match('^%s*(.-)%s*$')=='keko' then login.Visible=false body.Visible=true else loginStatus.Text='Key incorreta' end
end)
local targetBox=box(body,'Nome ou @ do jogador',0)
local behind=button(body,'EMOTE POR TRAS',42)
local front=button(body,'ABRACO PELA FRENTE',82)
local stopButton=button(body,'PARAR',122)
local status=make('TextLabel',body,{Size=UDim2.fromOffset(214,27),Position=UDim2.fromOffset(0,158),BackgroundTransparency=1,Text='Digite o nome do jogador',TextColor3=white,Font=Enum.Font.Gotham,TextSize=11,TextWrapped=true})
local connection,track,mode
local function stop()
 if connection then connection:Disconnect() connection=nil end
 if track then pcall(function() track:Stop() track:Destroy() end) track=nil end
 mode=nil
 behind.Text='EMOTE POR TRAS' front.Text='ABRACO PELA FRENTE'
end
local function findPlayer(query)
 query=query:lower():gsub('^%s+',''):gsub('%s+$',''):gsub('^@','')
 if query=='' then return nil end
 local matches={}
 for _,p in ipairs(Players:GetPlayers()) do
  if p~=me then
   if p.Name:lower()==query then return p end
   if p.Name:lower():sub(1,#query)==query or p.DisplayName:lower():sub(1,#query)==query then table.insert(matches,p) end
  end
 end
 if #matches==1 then return matches[1] end
 if #matches>1 then status.Text='Mais de um nome. Digite o @ completo.' end
 return nil
end
local function activate(kind)
 if mode==kind then stop() status.Text='Parado' return end
 stop()
 local target=findPlayer(targetBox.Text)
 if not target then if status.Text~='Mais de um nome. Digite o @ completo.' then status.Text='Jogador nao encontrado' end return end
 local char=me.Character
 local hum=char and char:FindFirstChildOfClass('Humanoid')
 local root=char and char:FindFirstChild('HumanoidRootPart')
 local targetRoot=target.Character and target.Character:FindFirstChild('HumanoidRootPart')
 if not hum or not root or not targetRoot then status.Text='Personagem indisponivel' return end
 if hum.RigType~=Enum.HumanoidRigType.R15 then status.Text='Use um personagem R15' return end
 local animator=hum:FindFirstChildOfClass('Animator')
 if not animator then status.Text='Animador nao encontrado' return end
 local anim=Instance.new('Animation')
 anim.AnimationId='rbxassetid://'..(kind=='back' and '115093486258005' or '100841599606623')
 local ok,result=pcall(function() return animator:LoadAnimation(anim) end)
 anim:Destroy()
 if not ok or not result then status.Text='Animacao nao carregou' return end
 track=result
 local played=pcall(function() track.Priority=Enum.AnimationPriority.Action track.Looped=true track:Play(.15) end)
 if not played then stop() status.Text='Animacao nao iniciou' return end
 mode=kind
 if kind=='back' then behind.Text='PARAR EMOTE' else front.Text='PARAR ABRACO' end
 status.Text='Com '..target.Name
 connection=RunService.Heartbeat:Connect(function()
  local tc=target.Character
  local tr=tc and tc:FindFirstChild('HumanoidRootPart')
  local th=tc and tc:FindFirstChildOfClass('Humanoid')
  if not gui.Parent or me.Character~=char or not root.Parent or hum.Health<=0 or not tr or not th or th.Health<=0 then
   stop() if gui.Parent then status.Text='Parado: personagem indisponivel' end return
  end
  if kind=='back' then root.CFrame=tr.CFrame*CFrame.new(0,0,1.1)
  else root.CFrame=tr.CFrame*CFrame.new(0,0,-1.1)*CFrame.Angles(0,math.pi,0) end
  root.AssemblyLinearVelocity=Vector3.new(0,0,0)
  root.AssemblyAngularVelocity=Vector3.new(0,0,0)
 end)
end
behind.MouseButton1Click:Connect(function() activate('back') end)
front.MouseButton1Click:Connect(function() activate('front') end)
stopButton.MouseButton1Click:Connect(function() stop() status.Text='Parado' end)
me.CharacterAdded:Connect(function() stop() if gui.Parent then status.Text='Personagem reiniciado' end end)
gui.Destroying:Connect(stop)
