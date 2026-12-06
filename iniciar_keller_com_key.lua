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
 if ok then gui:Destroy() else ocupado=false abrir.Text="ENTRAR" aviso.Text="Nao foi possivel abrir. Tente de novo." warn("Keller Hub: "..tostring(erro)) end
end)
