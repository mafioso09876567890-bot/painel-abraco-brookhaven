-- Painel separado para Murder Mystery 2. A key e local, nao protege o codigo.
local Players=game:GetService('Players')
local RS=game:GetService('ReplicatedStorage')
local UIS=game:GetService('UserInputService')
local me=Players.LocalPlayer
local env=type(getgenv)=='function' and getgenv() or _G
if type(env.KekoMM2Cleanup)=='function' then pcall(env.KekoMM2Cleanup) end
local running=true
local cons={}
local visuals={}
local roles={}
local lastRefresh=-math.huge
local esp=true
local function connect(signal,fn) local c=signal:Connect(fn);table.insert(cons,c);return c end
local gui=Instance.new('ScreenGui')
gui.Name='KekoMM2Luiz';gui.ResetOnSpawn=false;gui.Parent=me:WaitForChild('PlayerGui')
local function corner(parent) local c=Instance.new('UICorner');c.CornerRadius=UDim.new(0,8);c.Parent=parent end
local function new(class,parent,props) local x=Instance.new(class);for k,v in pairs(props) do x[k]=v end;x.Parent=parent;return x end
local function button(parent,text,pos,size,color)
 local b=new('TextButton',parent,{Text=text,Position=pos,Size=size,BackgroundColor3=color or Color3.fromRGB(48,58,93),TextColor3=Color3.new(1,1,1),TextSize=14,Font=Enum.Font.GothamBold});corner(b);return b
end
local function drag(handle,frame)
 local dragging=false;local start,origin
 connect(handle.InputBegan,function(input)
  if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then dragging=true;start=input.Position;origin=frame.Position end
 end)
 connect(UIS.InputChanged,function(input)
  if dragging and (input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseMovement) then
   local d=input.Position-start;frame.Position=UDim2.new(origin.X.Scale,origin.X.Offset+d.X,origin.Y.Scale,origin.Y.Offset+d.Y)
  end
 end)
 connect(UIS.InputEnded,function(input) if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false end end)
end
local toggle=button(gui,'MM2',UDim2.new(0,12,0.35,0),UDim2.fromOffset(64,43),Color3.fromRGB(100,78,195));drag(toggle,toggle)
local panel=new('Frame',gui,{Size=UDim2.fromOffset(250,245),Position=UDim2.new(.5,-125,.5,-122),BackgroundColor3=Color3.fromRGB(24,27,43)});corner(panel)
local title=new('TextLabel',panel,{Size=UDim2.new(1,-44,0,38),BackgroundTransparency=1,Text='KEKO | MM2  (arraste aqui)',TextColor3=Color3.new(1,1,1),TextSize=14,Font=Enum.Font.GothamBold});drag(title,panel)
local close=button(panel,'−',UDim2.new(1,-39,0,4),UDim2.fromOffset(34,30));connect(close.MouseButton1Click,function() panel.Visible=false end)
connect(toggle.MouseButton1Click,function() panel.Visible=not panel.Visible end)
local login=new('Frame',panel,{Position=UDim2.fromOffset(12,45),Size=UDim2.new(1,-24,1,-55),BackgroundTransparency=1})
local box=new('TextBox',login,{Size=UDim2.new(1,0,0,38),BackgroundColor3=Color3.fromRGB(40,45,65),TextColor3=Color3.new(1,1,1),PlaceholderText='Digite a key',Text='',ClearTextOnFocus=false,TextSize=16,Font=Enum.Font.Gotham});corner(box)
local enter=button(login,'ENTRAR',UDim2.fromOffset(0,50),UDim2.new(1,0,0,38),Color3.fromRGB(89,70,180))
local keymsg=new('TextLabel',login,{Position=UDim2.fromOffset(0,96),Size=UDim2.new(1,0,0,34),BackgroundTransparency=1,Text='',TextColor3=Color3.fromRGB(255,150,150),Font=Enum.Font.Gotham,TextSize=13})
local main=new('Frame',panel,{Position=UDim2.fromOffset(12,45),Size=UDim2.new(1,-24,1,-55),BackgroundTransparency=1,Visible=false})
local show=button(main,'ESP: LIGADO',UDim2.fromOffset(0,0),UDim2.new(1,0,0,37),Color3.fromRGB(50,120,89))
local fire=button(main,'ATIRAR NO MURDER',UDim2.fromOffset(0,45),UDim2.new(1,0,0,43),Color3.fromRGB(170,65,70))
local status=new('TextLabel',main,{Position=UDim2.fromOffset(0,95),Size=UDim2.new(1,0,0,76),BackgroundTransparency=1,Text='Aguardando dados da rodada...',TextWrapped=true,TextColor3=Color3.fromRGB(215,220,235),TextSize=13,Font=Enum.Font.Gotham,TextYAlignment=Enum.TextYAlignment.Top})
connect(enter.MouseButton1Click,function() if box.Text=='keko' then login.Visible=false;main.Visible=true;box.Text='' else keymsg.Text='Key incorreta. Tente novamente.' end end)
local colors={Murderer=Color3.fromRGB(255,65,65),Sheriff=Color3.fromRGB(60,160,255),Hero=Color3.fromRGB(255,215,60),Innocent=Color3.fromRGB(80,230,115),Unknown=Color3.fromRGB(165,165,175)}
local labels={Murderer='MURDER',Sheriff='XERIFE',Hero='HEROI',Innocent='INOCENTE',Unknown='DESCONHECIDO'}
local function clearVisual(p) local v=visuals[p];if v then if v.h then v.h:Destroy() end;if v.b then v.b:Destroy() end;visuals[p]=nil end end
local function cleanAll() for p in pairs(visuals) do clearVisual(p) end end
local function showPlayer(p,role)
 local char=p.Character;local head=char and (char:FindFirstChild('Head') or char:FindFirstChild('HumanoidRootPart'))
 if not char or not head then clearVisual(p);return end
 local v=visuals[p];if v and (v.char~=char or v.head~=head) then clearVisual(p);v=nil end
 if not v then
  local h=new('Highlight',char,{Name='KekoMM2ESP',Adornee=char,DepthMode=Enum.HighlightDepthMode.AlwaysOnTop,FillTransparency=.65,OutlineTransparency=0})
  local b=new('BillboardGui',head,{Name='KekoMM2Nome',Adornee=head,Size=UDim2.fromOffset(180,44),StudsOffset=Vector3.new(0,2.8,0),AlwaysOnTop=true})
  local t=new('TextLabel',b,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,TextStrokeTransparency=.25,Font=Enum.Font.GothamBold,TextSize=14})
  v={char=char,head=head,h=h,b=b,t=t};visuals[p]=v
 end
 local color=colors[role] or colors.Unknown;v.h.FillColor=color;v.h.OutlineColor=color;v.t.TextColor3=color;v.t.Text=p.DisplayName..' | '..(labels[role] or labels.Unknown)
end
local function playerRole(p)
 if os.clock()-lastRefresh>8 then return 'Unknown' end
 local r=roles[p.Name] or roles[tostring(p.UserId)]
 return colors[r] and r or 'Unknown'
end
connect(show.MouseButton1Click,function() esp=not esp;show.Text=esp and 'ESP: LIGADO' or 'ESP: DESLIGADO';if not esp then cleanAll() end end)
connect(fire.MouseButton1Click,function()
 if os.clock()-lastRefresh>8 then status.Text='Dados da rodada indisponiveis.';return end
 local target
 for _,p in ipairs(Players:GetPlayers()) do
  if p~=me and playerRole(p)=='Murderer' then
   if target then status.Text='Mais de um murder detectado; tiro cancelado.';return end
   target=p
  end
 end
 if not target then status.Text='Murder nao identificado nesta rodada.';return end
 local char=me.Character;local hum=char and char:FindFirstChildOfClass('Humanoid')
 if not hum or hum.Health<=0 then status.Text='Seu personagem precisa estar vivo.';return end
 local bag=me:FindFirstChild('Backpack');local gun=char:FindFirstChild('Gun') or (bag and bag:FindFirstChild('Gun'))
 if not gun then status.Text='Voce precisa da arma do xerife ou heroi.';return end
 local targetChar=target.Character;local targetHum=targetChar and targetChar:FindFirstChildOfClass('Humanoid');local root=targetChar and targetChar:FindFirstChild('HumanoidRootPart')
 if not root or not targetHum or targetHum.Health<=0 then status.Text='Murder indisponivel ou eliminado.';return end
 local remote=gun:FindFirstChild('ShootGun',true)
 if not remote or not remote:IsA('RemoteFunction') then status.Text='Comando de tiro nao encontrado no jogo.';return end
 if gun.Parent~=char then hum:EquipTool(gun) end
 status.Text='Tentando atirar em '..target.DisplayName..'...'
 task.spawn(function()
  local ok=pcall(function() remote:InvokeServer(1,root.Position,'AH') end)
  if running then status.Text=ok and 'Comando de tiro enviado. Confira no jogo.' or 'Nao foi possivel enviar o tiro.' end
 end)
end)
connect(Players.PlayerRemoving,function(p) clearVisual(p) end)
env.KekoMM2Cleanup=function() running=false;cleanAll();for _,c in ipairs(cons) do c:Disconnect() end;gui:Destroy() end
-- Consultas isoladas para que uma chamada lenta nao trave o painel.
task.spawn(function()
 while running do
  local remotes=RS:FindFirstChild('Remotes');local extras=remotes and remotes:FindFirstChild('Extras')
  local remote=RS:FindFirstChild('GetPlayerData') or (extras and extras:FindFirstChild('GetPlayerData'))
  if remote and remote:IsA('RemoteFunction') then
   local ok,data=pcall(function() return remote:InvokeServer() end)
   local nextRoles={}
   if ok and type(data)=='table' then
    for name,info in pairs(data) do if type(info)=='table' and type(info.Role)=='string' and colors[info.Role] then nextRoles[tostring(name)]=info.Role end end
    roles=nextRoles;lastRefresh=os.clock()
   end
  end
  task.wait(2)
 end
end)
task.spawn(function()
 while running do
  if esp and main.Visible then for _,p in ipairs(Players:GetPlayers()) do if p~=me then showPlayer(p,playerRole(p)) end end end
  task.wait(.7)
 end
end)
