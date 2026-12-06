do
 local Players=game:GetService('Players')
 local RunService=game:GetService('RunService')
 local me=Players.LocalPlayer
 local gui=me:WaitForChild('PlayerGui'):FindFirstChild('AbracoBrook')
 if not gui then return end
 local car=gui:FindFirstChild('Extra_carro',true)
 local fly
 for _,o in ipairs(gui:GetDescendants()) do if o:IsA('TextButton') and o.Text:match('^FLY:') then fly=o break end end
 if not car or not fly then warn('Abas de carro ou jogador nao encontradas') return end
 local player=fly.Parent local scroll=car.Parent
 local function addButton(parent,text,y)
  local b=Instance.new('TextButton') b.Position=UDim2.fromOffset(0,y) b.Size=UDim2.fromOffset(185,40)
  b.BackgroundColor3=Color3.fromRGB(30,35,45) b.TextColor3=Color3.new(1,1,1)
  b.Text=text b.TextScaled=true b.Font=Enum.Font.GothamBold b.Parent=parent
  local lim=Instance.new('UITextSizeConstraint',b) lim.MaxTextSize=13
  local corner=Instance.new('UICorner',b) corner.CornerRadius=UDim.new(0,6)
  return b
 end
 local function bottom(page)
  local n=0
  for _,o in ipairs(page:GetChildren()) do if o:IsA('GuiObject') and o.Position.Y.Scale==0 and o.Size.Y.Scale==0 then n=math.max(n,o.Position.Y.Offset+o.Size.Y.Offset) end end
  return n+5
 end
 local carY=bottom(car) local carTotal=carY+180
 car.Size=UDim2.fromOffset(190,math.max(car.Size.Y.Offset,carTotal))
 local brake=addButton(car,'FREAR CARRO',carY)
 local upright=addButton(car,'DESVIRAR CARRO',carY+45)
 local rainbow=addButton(car,'CARRO ARCO-IRIS: OFF',carY+90)
 local speed=addButton(car,'VELOCIDADE ATUAL: --',carY+135)
 local function seatAtual()
  local c=me.Character local h=c and c:FindFirstChildOfClass('Humanoid') local seat=h and h.SeatPart
  if seat and seat:IsA('VehicleSeat') and seat.Occupant==h then return seat end
 end
 brake.MouseButton1Click:Connect(function()
  local seat=seatAtual() if not seat then brake.Text='SENTE NO CARRO' return end
  local ok=pcall(function() seat.AssemblyLinearVelocity=Vector3.new(0,0,0) seat.AssemblyAngularVelocity=Vector3.new(0,0,0) end)
  brake.Text=ok and 'FREAR CARRO' or 'NAO CONSEGUI FREAR'
 end)
 upright.MouseButton1Click:Connect(function()
  local seat=seatAtual() if not seat then upright.Text='SENTE NO CARRO' return end
  local ok=pcall(function()
   local look=seat.CFrame.LookVector local horizontal=Vector3.new(look.X,0,look.Z)
   if horizontal.Magnitude<0.01 then horizontal=Vector3.new(0,0,-1) end
   local pos=seat.Position+Vector3.new(0,3,0)
   seat.CFrame=CFrame.lookAt(pos,pos+horizontal.Unit)
   seat.AssemblyAngularVelocity=Vector3.new(0,0,0)
  end)
  upright.Text=ok and 'DESVIRAR CARRO' or 'NAO CONSEGUI DESVIRAR'
 end)
 local isRainbow=false local painted={} local paintedModel
 local function restoreColors()
  for part,color in pairs(painted) do if part and part.Parent then pcall(function() part.Color=color end) end end
  painted={} paintedModel=nil
 end
 rainbow.MouseButton1Click:Connect(function()
  if isRainbow then isRainbow=false restoreColors() rainbow.Text='CARRO ARCO-IRIS: OFF' return end
  local seat=seatAtual() local model=seat and seat:FindFirstAncestorOfClass('Model')
  if not model then rainbow.Text='SENTE NO CARRO' return end
  paintedModel=model
  for _,o in ipairs(model:GetDescendants()) do if o:IsA('BasePart') then painted[o]=o.Color end end
  if not next(painted) then paintedModel=nil rainbow.Text='CARRO NAO ENCONTRADO' return end
  isRainbow=true rainbow.Text='CARRO ARCO-IRIS: ON'
 end)
 local playerY=bottom(player) local playerTotal=playerY+90
 player.Size=UDim2.fromOffset(190,math.max(player.Size.Y.Offset,playerTotal))
 local sit=addButton(player,'SENTAR',playerY)
 local torch=addButton(player,'LANTERNA: OFF',playerY+45)
 sit.MouseButton1Click:Connect(function()
  local c=me.Character local h=c and c:FindFirstChildOfClass('Humanoid')
  if h then h.Sit=true sit.Text='SENTAR' else sit.Text='SEM PERSONAGEM' end
 end)
 local lightOn=false local light
 local function clearLight() if light then light:Destroy() light=nil end end
 local function makeLight(c)
  clearLight()
  local root=c and (c:FindFirstChild('HumanoidRootPart') or c:WaitForChild('HumanoidRootPart',10))
  if not lightOn or not root or me.Character~=c or not gui.Parent then return end
  light=Instance.new('PointLight') light.Name='KellerLanterna' light.Brightness=2 light.Range=25 light.Shadows=false light.Parent=root
 end
 torch.MouseButton1Click:Connect(function()
  lightOn=not lightOn torch.Text=lightOn and 'LANTERNA: ON' or 'LANTERNA: OFF'
  if lightOn then task.spawn(makeLight,me.Character) else clearLight() end
 end)
 local charCon=me.CharacterAdded:Connect(function(c) if lightOn then task.spawn(makeLight,c) end end)
 local elapsed=0
 local tickCon=RunService.Heartbeat:Connect(function(dt)
  elapsed=elapsed+dt if elapsed<0.2 then return end elapsed=0
  local seat=seatAtual()
  if car.Visible then speed.Text=seat and ('VELOCIDADE ATUAL: '..math.floor(seat.AssemblyLinearVelocity.Magnitude+0.5)) or 'VELOCIDADE ATUAL: --' end
  if isRainbow then
   if not seat or not paintedModel or not seat:IsDescendantOf(paintedModel) then
    isRainbow=false restoreColors() rainbow.Text='CARRO ARCO-IRIS: OFF'
   else
    local color=Color3.fromHSV((os.clock()*0.2)%1,0.8,1)
    for part in pairs(painted) do if part.Parent then part.Color=color end end
   end
  end
 end)
 local function expand()
  local required=car.Visible and carTotal or (player.Visible and playerTotal or 0)
  if required>scroll.CanvasSize.Y.Offset then scroll.CanvasSize=UDim2.fromOffset(0,required) end
 end
 local canvasCon=scroll:GetPropertyChangedSignal('CanvasSize'):Connect(expand)
 local carCon=car:GetPropertyChangedSignal('Visible'):Connect(expand)
 local playerCon=player:GetPropertyChangedSignal('Visible'):Connect(expand)
 expand()
 gui.Destroying:Connect(function()
  charCon:Disconnect() tickCon:Disconnect() canvasCon:Disconnect() carCon:Disconnect() playerCon:Disconnect()
  restoreColors() clearLight()
 end)
end
