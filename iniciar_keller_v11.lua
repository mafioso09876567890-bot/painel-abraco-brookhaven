local url="https://raw.githubusercontent.com/mafioso09876567890-bot/painel-abraco-brookhaven/main/iniciar_keller_v10.lua"
local codigo=game:HttpGet(url)
local needle="local iniciar,erro=loadstring(codigo)"
local a,b=string.find(codigo,needle,1,true)
assert(a and not string.find(codigo,needle,b+1,true),"Keller v10 mudou")
local patch=[==[
trocar("loadstring(game:HttpGet(\"https://raw.githubusercontent.com/mafioso09876567890-bot/painel-abraco-brookhaven/main/funcoes_carro_v10.lua\"))()","loadstring(game:HttpGet(\"https://raw.githubusercontent.com/mafioso09876567890-bot/painel-abraco-brookhaven/main/funcoes_carro_v11.lua\"))()")
trocar("invis.MouseButton1Click:Connect(function()","local function toggleInvisible()")
trocar(" invis.Text='INVISIBLE: LIGADO'\nend)\nfly.MouseButton1Click:Connect(function()"," invis.Text='INVISIBLE: LIGADO'\nend\ninvis.MouseButton1Click:Connect(toggleInvisible)\nlocal invisBridge=Instance.new('BindableFunction') invisBridge.Name='KellerInvisibleBinding' invisBridge.Parent=gui\ninvisBridge.OnInvoke=function() toggleInvisible() return invis.Text end\nfly.MouseButton1Click:Connect(function()")
trocar(" noclipBtn.MouseButton1Click:Connect(function()\n  noclip=not noclip\n  noclipBtn.Text=noclip and 'ATRAVESSAR: ON' or 'ATRAVESSAR: OFF'\n  if not noclip then restoreCollision() end\n end)"," local function setNoclip(value)\n  if value=='get' then return noclip end\n  if value==nil then noclip=not noclip else noclip=value==true end\n  noclipBtn.Text=noclip and 'ATRAVESSAR: ON' or 'ATRAVESSAR: OFF'\n  if not noclip then restoreCollision() end\n  return noclip\n end\n noclipBtn.MouseButton1Click:Connect(function() setNoclip(nil) end)\n local bridge=Instance.new('BindableFunction') bridge.Name='KellerNoclipBinding' bridge.Parent=gui\n bridge.OnInvoke=setNoclip")
]==]
codigo=string.sub(codigo,1,a-1)..patch..string.sub(codigo,a)
local run,err=loadstring(codigo)
assert(run,err)
run()
