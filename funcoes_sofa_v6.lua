do
 local Players=game:GetService('Players')
 local me=Players.LocalPlayer
 local gui=me:WaitForChild('PlayerGui'):FindFirstChild('AbracoBrook')
 if not gui then return end
 local tp
 for _,o in ipairs(gui:GetDescendants()) do
  if o:IsA('TextButton') and o.Text=='TP PLAYER' then tp=o break end
 end
 if not tp then warn('Aba Troll nao encontrada') return end
 local page=tp.Parent local scroll=page.Parent
 local bottom=0
 for _,o in ipairs(page:GetChildren()) do
  if o:IsA('GuiObject') and o.Position.Y.Scale==0 and o.Size.Y.Scale==0 then bottom=math.max(bottom,o.Position.Y.Offset+o.Size.Y.Offset) end
 end
 local y=bottom+5 local total=y+100
 page.Size=UDim2.fromOffset(190,math.max(page.Size.Y.Offset,total))
 local function item(kind,text,offset,height)
  local o=Instance.new(kind) o.Name='KellerSofa' o.Position=UDim2.fromOffset(0,offset) o.Size=UDim2.fromOffset(185,height)
  o.BackgroundColor3=Color3.fromRGB(30,35,45) o.TextColor3=Color3.new(1,1,1)
  o.Font=Enum.Font.GothamBold o.TextScaled=true o.Text=text o.Parent=page
  local limit=Instance.new('UITextSizeConstraint',o) limit.MaxTextSize=13
  local corner=Instance.new('UICorner',o) corner.CornerRadius=UDim.new(0,6)
  return o
 end
 local btn=item('TextButton','SOFA PARA VOID',y,40)
 local status=item('TextLabel','Equipe o sofa e convide um amigo',y+45,50)
 btn.MouseButton1Click:Connect(function()
  local character=me.Character local root=character and character:FindFirstChild('HumanoidRootPart')
  local sofa=character and character:FindFirstChild('Couch')
  if not root then status.Text='SEM PERSONAGEM' return end
  if not sofa then status.Text='EQUIPE O SOFA PRIMEIRO' return end
  local passenger
  for _,o in ipairs(sofa:GetDescendants()) do
   if (o:IsA('Seat') or o:IsA('VehicleSeat')) and o.Occupant and o.Occupant.Parent~=character then passenger=o.Occupant break end
  end
  if not passenger then status.Text='AMIGO PRECISA SENTAR NO SOFA' return end
  local voidY=workspace.FallenPartsDestroyHeight-30
  local ok=pcall(function() root.CFrame=CFrame.new(root.Position.X,voidY,root.Position.Z) end)
  status.Text=ok and 'TENTATIVA ENVIADA' or 'NAO FOI POSSIVEL'
 end)
 local function expand()
  if page.Visible and scroll.CanvasSize.Y.Offset<total then scroll.CanvasSize=UDim2.fromOffset(0,total) end
 end
 local a=scroll:GetPropertyChangedSignal('CanvasSize'):Connect(expand)
 local b=page:GetPropertyChangedSignal('Visible'):Connect(expand)
 expand()
 gui.Destroying:Connect(function() a:Disconnect() b:Disconnect() end)
end
