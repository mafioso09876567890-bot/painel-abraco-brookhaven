local P=game:GetService('Players').LocalPlayer
local W=game:GetService('Workspace')
local parent=P:WaitForChild('PlayerGui')
if type(gethui)=='function' then local ok,result=pcall(gethui); if ok and result then parent=result end end
local G=Instance.new('ScreenGui',parent)
G.Name='DoorsQueco'; G.ResetOnSpawn=false
local F=Instance.new('Frame',G); F.Size=UDim2.fromOffset(200,235); F.Position=UDim2.new(0,15,0.3,0); F.BackgroundColor3=Color3.fromRGB(24,24,28); F.Active=true; F.Draggable=true
local T=Instance.new('TextLabel',F); T.Size=UDim2.new(1,0,0,30); T.Text='DOORS - arraste aqui'; T.TextColor3=Color3.new(1,1,1); T.BackgroundColor3=Color3.fromRGB(48,48,56)
local state={false,false,false,false}; local alive=true; local oldSpeed=nil; local marks={}; local seen=setmetatable({},{__mode='k'})
local function clear(kind)
 for obj,v in pairs(marks) do if v.kind==kind then v.gui:Destroy(); marks[obj]=nil end end
end
local function mark(obj,kind,label,color)
 if marks[obj] then return end
 local part=obj:IsA('BasePart') and obj or obj:FindFirstChildWhichIsA('BasePart',true)
 if not part then return end
 local b=Instance.new('BillboardGui'); b.Name='QuecoESP'; b.Adornee=part; b.AlwaysOnTop=true; b.Size=UDim2.fromOffset(130,30); b.StudsOffset=Vector3.new(0,2,0); b.Parent=G
 local l=Instance.new('TextLabel',b); l.Size=UDim2.fromScale(1,1); l.BackgroundTransparency=1; l.Text=label; l.TextColor3=color; l.TextStrokeTransparency=0; l.TextScaled=true
 marks[obj]={gui=b,kind=kind}
end
local names={'ESP portas','ESP itens','Velocidade','Aviso monstros'}
local function humanoid() local c=P.Character; return c and c:FindFirstChildOfClass('Humanoid') end
for i,name in ipairs(names) do
 local b=Instance.new('TextButton',F); b.Size=UDim2.new(1,-20,0,32); b.Position=UDim2.fromOffset(10,30+(i-1)*37); b.BackgroundColor3=Color3.fromRGB(55,55,62); b.TextColor3=Color3.new(1,1,1); b.Text=name..': OFF'
 b.MouseButton1Click:Connect(function()
  state[i]=not state[i]; b.Text=name..(state[i] and ': ON' or ': OFF')
  if i<=2 and not state[i] then clear(i) end
  if i==3 then local h=humanoid(); if h then if state[i] then oldSpeed=h.WalkSpeed; h.WalkSpeed=24 elseif oldSpeed then h.WalkSpeed=oldSpeed; oldSpeed=nil end end end
 end)
end
local X=Instance.new('TextButton',F); X.Size=UDim2.new(1,-20,0,30); X.Position=UDim2.fromOffset(10,188); X.Text='Fechar'; X.MouseButton1Click:Connect(function() alive=false; local h=humanoid(); if h and oldSpeed then h.WalkSpeed=oldSpeed end; G:Destroy() end)
local items={KeyObtain=true,LeverForGate=true,Flashlight=true,Lighter=true,Lockpick=true,Vitamins=true,Bandage=true,Crucifix=true,Shears=true}
local monsters={RushMoving='Rush',AmbushMoving='Ambush',Eyes='Eyes',Screech='Screech',FigureRagdoll='Figure',SeekMoving='Seek',A60='A-60',A120='A-120'}
task.spawn(function()
 while alive do
  local rooms=W:FindFirstChild('CurrentRooms')
  if rooms and (state[1] or state[2]) then
   for _,v in ipairs(rooms:GetDescendants()) do
    if state[1] and v.Name=='Door' and v:IsA('Model') then mark(v,1,'PORTA',Color3.fromRGB(80,255,100)) end
    if state[2] and items[v.Name] and (v:IsA('Model') or v:IsA('Tool')) then mark(v,2,v.Name,Color3.fromRGB(255,220,60)) end
   end
  end
  if state[4] then
   for _,v in ipairs(W:GetDescendants()) do
    local n=monsters[v.Name]
    if n and (v:IsA('Model') or v:IsA('BasePart')) and not seen[v] then
     seen[v]=true; T.Text='CUIDADO: '..n
     task.delay(4,function() if alive then T.Text='DOORS - arraste aqui' end end)
    end
   end
  end
  for obj,v in pairs(marks) do if not obj:IsDescendantOf(W) then v.gui:Destroy(); marks[obj]=nil end end
  task.wait(2)
 end
end)
