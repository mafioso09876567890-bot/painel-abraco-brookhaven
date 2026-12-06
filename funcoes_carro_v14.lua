do
 local Players=game:GetService('Players')
 local RunService=game:GetService('RunService')
 local Input=game:GetService('UserInputService')
 local me=Players.LocalPlayer
 local gui=me:WaitForChild('PlayerGui'):FindFirstChild('AbracoBrook')
 if not gui then warn('Painel nao encontrado') return end
 local menu=gui:FindFirstChild('MenuLateral',true)
 local fly
 for _,o in ipairs(gui:GetDescendants()) do
  if o:IsA('TextButton') and o.Text:match('^FLY:') then fly=o break end
 end
 if not menu or not fly then warn('Painel compativel nao encontrado') return end
 local scroll=fly.Parent.Parent
 local page=Instance.new('Frame') page.Name='Extra_carro' page.Size=UDim2.fromOffset(190,280) page.BackgroundTransparency=1 page.Visible=false page.Parent=scroll
 local function make(kind,text,x,y,w,h,parent)
  local b=Instance.new(kind) b.Position=UDim2.fromOffset(x,y) b.Size=UDim2.fromOffset(w,h)
  b.BackgroundColor3=Color3.fromRGB(30,35,45) b.TextColor3=Color3.new(1,1,1)
  b.Text=text b.TextScaled=true b.Font=Enum.Font.GothamBold b.Parent=parent
  local limit=Instance.new('UITextSizeConstraint',b) limit.MaxTextSize=13
  local corner=Instance.new('UICorner',b) corner.CornerRadius=UDim.new(0,6)
  local stroke=Instance.new('UIStroke',b) stroke.Color=Color3.fromRGB(48,48,54) stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
  return b
 end
 local tab=make('TextButton','CARRO',0,0,90,40,menu)
 local buttonPage=Instance.new('Frame') buttonPage.Name='Extra_botao' buttonPage.Size=UDim2.fromOffset(190,365) buttonPage.BackgroundTransparency=1 buttonPage.Visible=false buttonPage.Parent=scroll
 local buttonTab=make('TextButton','BOTAO',0,0,90,40,menu)
 local speedLabel=make('TextLabel','VELOCIDADE',0,0,90,40,page)
 local input=make('TextBox','100',95,0,90,40,page) input.ClearTextOnFocus=false input.PlaceholderText='10 a 1000'
 local apply=make('TextButton','APLICAR VELOCIDADE',0,45,185,40,page)
 local turboLabel=make('TextLabel','VEL. TURBO',0,90,90,40,page)
 local turboInput=make('TextBox','100',95,90,90,40,page) turboInput.ClearTextOnFocus=false turboInput.PlaceholderText='10 a 1000'
 local hint=make('TextButton','BOTAO TURBO: OFF',0,0,185,40,buttonPage)
 local flyButton=make('TextButton','FLY V4 + NOCLIP: OFF',0,45,185,40,buttonPage)
 local invisButton=make('TextButton','INVISIBLE',0,90,185,40,buttonPage)
 local moveButton=make('TextButton','MOVER BOTAO: OFF',0,135,185,40,buttonPage)
 local smaller=make('TextButton','TAMANHO -',0,180,90,40,buttonPage)
 local bigger=make('TextButton','TAMANHO +',95,180,90,40,buttonPage)
 local maxLabel=make('TextLabel','VEL. TURBO',0,225,90,40,buttonPage)
 local maxInput=make('TextBox','100',95,225,90,40,buttonPage) maxInput.ClearTextOnFocus=false maxInput.PlaceholderText='10 a 1000'
 local stopButton=make('TextButton','PARAR TURBO',0,270,185,40,buttonPage)
 local explain=make('TextLabel','Toque no turbo para ligar ou desligar',0,315,185,45,buttonPage)

 local turbo=make('TextButton','TURBO',0,0,58,58,gui)
 turbo.Name='KellerTurboFlutuante' turbo.AnchorPoint=Vector2.new(1,0.5)
 turbo.Position=UDim2.new(1,-12,0.55,0) turbo.Size=UDim2.fromOffset(58,58)
 turbo.BackgroundColor3=Color3.fromRGB(17,70,145) turbo.ZIndex=50
 local round=turbo:FindFirstChildOfClass('UICorner') if round then round.CornerRadius=UDim.new(1,0) end
 turbo.Visible=false
 local boosting=false
 local boostSeat=nil
 local moving=false
 local dragInput,dragStart,dragPosition,dragAbsolute=nil,nil,nil,nil
 local function releaseTurbo() boosting=false boostSeat=nil turbo.Text='TURBO' end
 hint.MouseButton1Click:Connect(function()
  turbo.Visible=not turbo.Visible
  if not turbo.Visible then releaseTurbo() end
  hint.Text=turbo.Visible and 'BOTAO TURBO: ON' or 'BOTAO TURBO: OFF'
 end)
 local reset=make('TextButton','VELOCIDADE NORMAL',0,180,185,40,page)
 local status=make('TextLabel','Sente no banco de motorista',0,225,185,50,page)
 local function seatAtual()
  local character=me.Character
  local humanoid=character and character:FindFirstChildOfClass('Humanoid')
  local seat=humanoid and humanoid.SeatPart
  if seat and seat:IsA('VehicleSeat') and seat.Occupant==humanoid then return seat end
 end
 local modifiedSeat,previousSpeed
 local function restore()
  if modifiedSeat and modifiedSeat.Parent and previousSpeed then
   pcall(function() modifiedSeat.MaxSpeed=previousSpeed end)
  end
  modifiedSeat=nil previousSpeed=nil
 end
 apply.MouseButton1Click:Connect(function()
  local seat=seatAtual()
  if not seat then status.Text='Sente no banco de motorista' return end
  local number=tonumber(input.Text)
  if not number then status.Text='Digite um numero de 10 a 1000' return end
  number=math.clamp(number,10,1000) input.Text=tostring(number)
  if modifiedSeat~=seat then restore() modifiedSeat=seat previousSpeed=seat.MaxSpeed end
  local ok=pcall(function() seat.MaxSpeed=number end)
  status.Text=ok and 'VELOCIDADE APLICADA' or 'NAO FOI POSSIVEL APLICAR'
 end)
 turbo.MouseButton1Click:Connect(function()
  if moving then return end
  if boosting then releaseTurbo() return end
  if not turbo.Visible then return end
  local seat=seatAtual()
  if not seat then status.Text='Sente no banco de motorista' return end
  local speed=tonumber(maxInput.Text)
  if not speed then status.Text='Digite turbo de 10 a 1000' return end
  speed=math.clamp(speed,10,1000) maxInput.Text=tostring(speed) turboInput.Text=tostring(speed)
  boosting=true boostSeat=seat turbo.Text='TURBO ON'
 end)
 local function clearDrag() dragInput=nil dragStart=nil dragPosition=nil dragAbsolute=nil end
 moveButton.MouseButton1Click:Connect(function()
  moving=not moving clearDrag()
  if moving then releaseTurbo() end
  moveButton.Text=moving and 'MOVER BOTAO: ON' or 'MOVER BOTAO: OFF'
 end)
 local function resize(delta)
  local size=math.clamp(turbo.Size.X.Offset+delta,38,120)
  turbo.Size=UDim2.fromOffset(size,size)
 end
 smaller.MouseButton1Click:Connect(function() resize(-10) end)
 bigger.MouseButton1Click:Connect(function() resize(10) end)
 stopButton.MouseButton1Click:Connect(releaseTurbo)
 local function syncTurbo(box,other)
  local value=math.clamp(tonumber(box.Text) or 100,10,1000)
  box.Text=tostring(value) other.Text=tostring(value)
 end
 maxInput.FocusLost:Connect(function() syncTurbo(maxInput,turboInput) end)
 turboInput.FocusLost:Connect(function() syncTurbo(turboInput,maxInput) end)

 turbo.InputBegan:Connect(function(inputObject)
  if not moving or dragInput or not turbo.Visible then return end
  if inputObject.UserInputType~=Enum.UserInputType.Touch and inputObject.UserInputType~=Enum.UserInputType.MouseButton1 then return end
  dragInput=inputObject dragStart=inputObject.Position dragPosition=turbo.Position dragAbsolute=turbo.AbsolutePosition
 end)
 local dragChange=Input.InputChanged:Connect(function(inputObject)
  if not dragInput or not dragStart or not moving then return end
  if inputObject~=dragInput and not (dragInput.UserInputType==Enum.UserInputType.MouseButton1 and inputObject.UserInputType==Enum.UserInputType.MouseMovement) then return end
  local delta=inputObject.Position-dragStart
  local camera=workspace.CurrentCamera
  if camera then
   local view=camera.ViewportSize
   local maxX=math.max(0,view.X-turbo.AbsoluteSize.X)
   local maxY=math.max(0,view.Y-turbo.AbsoluteSize.Y)
   local dx=math.clamp(dragAbsolute.X+delta.X,0,maxX)-dragAbsolute.X
   local dy=math.clamp(dragAbsolute.Y+delta.Y,0,maxY)-dragAbsolute.Y
   turbo.Position=UDim2.new(dragPosition.X.Scale,dragPosition.X.Offset+dx,dragPosition.Y.Scale,dragPosition.Y.Offset+dy)
  end
 end)
 local dragEnd=Input.InputEnded:Connect(function(inputObject)
  if dragInput and (inputObject==dragInput or (dragInput.UserInputType==Enum.UserInputType.MouseButton1 and inputObject.UserInputType==Enum.UserInputType.MouseButton1)) then clearDrag() end
 end)
 local focusEnd=Input.WindowFocusReleased:Connect(function() releaseTurbo() clearDrag() end)
 local boostConnection=RunService.PreSimulation:Connect(function()
  if not boosting or not turbo.Visible then return end
  local seat=seatAtual()
  if not seat or seat~=boostSeat then releaseTurbo() return end
  local targetSpeed=math.clamp(tonumber(maxInput.Text) or 100,10,1000)
  local ok=pcall(function()
   local velocity=seat.AssemblyLinearVelocity
   local direction=seat.CFrame.LookVector
   local horizontal=Vector3.new(direction.X,0,direction.Z)
   if horizontal.Magnitude<0.01 then return end
   horizontal=horizontal.Unit
   seat.AssemblyLinearVelocity=horizontal*targetSpeed+Vector3.new(0,velocity.Y,0)
  end)
  if not ok then releaseTurbo() status.Text='NAO FOI POSSIVEL USAR TURBO' end
 end)
 local flyController=nil
 local ownedNoclip=false
 local function noclipBinding() return gui:FindFirstChild('KellerNoclipBinding') end
 local function finishFlyNoclip()
  local binding=noclipBinding()
  if ownedNoclip and binding then pcall(function() binding:Invoke(false) end) end
  ownedNoclip=false flyButton.Text='FLY V4 + NOCLIP: OFF'
 end
 flyButton.MouseButton1Click:Connect(function()
  local ok,err=pcall(function()
   if flyController and flyController:GetState().Flying then
    flyController:SetFlying(false) finishFlyNoclip() return
   end
   if not flyController or flyController:GetState().Destroyed then
    local url='https://raw.githubusercontent.com/Ericberpa/fly-gui/c4f4b3d47996a74d5c7db0c74c92394a0a579857/fly.lua'
    flyController=loadstring(game:HttpGet(url))()
   end
   local binding=noclipBinding()
   if not binding then flyButton.Text='NOCLIP INDISPONIVEL' return end
   if flyController:SetFlying(true) then
    local already=binding:Invoke('get')
    if not already then binding:Invoke(true) ownedNoclip=true end
    flyButton.Text='FLY V4 + NOCLIP: ON'
   else flyButton.Text='NAO FOI POSSIVEL VOAR' end
  end)
  if not ok then finishFlyNoclip() flyButton.Text='FLY V4 INDISPONIVEL' warn('Falha no Fly V4: '..tostring(err)) end
 end)
 invisButton.MouseButton1Click:Connect(function()
  local binding=gui:FindFirstChild('KellerInvisibleBinding')
  if not binding then invisButton.Text='INVISIBLE INDISPONIVEL' return end
  local ok,result=pcall(function() return binding:Invoke() end)
  invisButton.Text=ok and result or 'INVISIBLE INDISPONIVEL'
 end)
 local monitor=RunService.Heartbeat:Connect(function()
  if ownedNoclip and flyController then
   local ok,state=pcall(function() return flyController:GetState() end)
   if not ok or not state.Flying then finishFlyNoclip() end
  end
 end)
 reset.MouseButton1Click:Connect(function() restore() status.Text='VELOCIDADE RESTAURADA' end)
 tab.MouseButton1Click:Connect(function()
  for _,child in ipairs(scroll:GetChildren()) do if child:IsA('Frame') then child.Visible=false end end
  page.Visible=true scroll.CanvasPosition=Vector2.new(0,0) scroll.CanvasSize=UDim2.fromOffset(0,280)
 end)
 buttonTab.MouseButton1Click:Connect(function()
  for _,child in ipairs(scroll:GetChildren()) do if child:IsA('Frame') then child.Visible=false end end
  buttonPage.Visible=true scroll.CanvasPosition=Vector2.new(0,0) scroll.CanvasSize=UDim2.fromOffset(0,365)
 end)
 local connections={}
 local function watchButton(b)
  if b:IsA('TextButton') then
   if b~=tab then table.insert(connections,b.MouseButton1Click:Connect(function() page.Visible=false end)) end
   if b~=buttonTab then table.insert(connections,b.MouseButton1Click:Connect(function() buttonPage.Visible=false end)) end
  end
 end
 for _,b in ipairs(menu:GetChildren()) do watchButton(b) end
 local menuConnection=menu.ChildAdded:Connect(watchButton)
 local seatConnection=RunService.Heartbeat:Connect(function()
  if modifiedSeat and seatAtual()~=modifiedSeat then restore() end
 end)
 gui.Destroying:Connect(function()
  releaseTurbo() restore() monitor:Disconnect()
  if flyController then pcall(function() flyController:Destroy() end) end
  finishFlyNoclip() menuConnection:Disconnect() seatConnection:Disconnect() boostConnection:Disconnect() focusEnd:Disconnect() dragChange:Disconnect() dragEnd:Disconnect()
  for _,connection in ipairs(connections) do connection:Disconnect() end
 end)
end
