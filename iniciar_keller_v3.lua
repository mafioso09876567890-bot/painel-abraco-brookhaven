local t={}
for i=1,12 do
 t[i]=game:HttpGet(("https://raw.githubusercontent.com/mafioso09876567890-bot/painel-abraco-brookhaven/main/trecho%02d.txt"):format(i))
end
local codigo=table.concat(t)
local function trocar(antes,depois)
 local a,b=string.find(codigo,antes,1,true)
 if not a then error("Nao foi possivel ajustar o visual do Keller Hub") end
 codigo=string.sub(codigo,1,a-1)..depois..string.sub(codigo,b+1)
end
trocar("local title=item(panel,'TextLabel','ABRACO HUB',0,0,255,35)","local title=item(panel,'TextLabel','KELLER HUB | Brookhaven',0,0,255,35)\ntitle.BackgroundColor3=Color3.fromRGB(20,20,24) title.TextXAlignment=Enum.TextXAlignment.Left")
trocar("s.Color=Color3.new(1,1,1) s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border","s.Color=Color3.fromRGB(48,48,54) s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border")
trocar("local menu=Instance.new('ScrollingFrame',panel)","local menu=Instance.new('ScrollingFrame',panel) menu.Name='MenuLateral'")
trocar("local lim=Instance.new('UITextSizeConstraint',b) lim.MaxTextSize=16 style(b) return b","local lim=Instance.new('UITextSizeConstraint',b) lim.MaxTextSize=13 style(b)\n if parent.Name=='MenuLateral' then\n  b.BackgroundColor3=Color3.fromRGB(24,24,29) b.TextXAlignment=Enum.TextXAlignment.Left\n  if text=='Abracos' then b:FindFirstChildOfClass('UIStroke').Color=Color3.fromRGB(170,45,220) end\n  b.MouseButton1Click:Connect(function()\n   for _,other in ipairs(parent:GetChildren()) do\n    if other:IsA('TextButton') then local stroke=other:FindFirstChildOfClass('UIStroke') if stroke then stroke.Color=Color3.fromRGB(48,48,54) end end\n   end\n   local stroke=b:FindFirstChildOfClass('UIStroke') if stroke then stroke.Color=Color3.fromRGB(170,45,220) end\n  end)\n end\n return b")
trocar("panel.Size=UDim2.fromOffset(300,200) panel.Position=UDim2.new(.5,-150,.15,0)","panel.Size=UDim2.fromOffset(350,240) panel.Position=UDim2.new(.5,-175,.12,0)")
trocar("local close=item(panel,'TextButton','-',255,0,45,35)","local close=item(panel,'TextButton','-',305,0,45,35)")
trocar("menu.Size=UDim2.fromOffset(95,155)","menu.Size=UDim2.fromOffset(95,195)")
trocar("scroll.Size=UDim2.fromOffset(195,155)","scroll.Size=UDim2.fromOffset(245,195)")
trocar("local title=item(panel,'TextLabel','KELLER HUB | Brookhaven',0,0,255,35)","local title=item(panel,'TextLabel','KELLER HUB | Brookhaven',0,0,305,35)")
trocar("local scroll=Instance.new('ScrollingFrame',panel) scroll.Position=UDim2.fromOffset(100,40) scroll.Size=UDim2.fromOffset(245,195) scroll.BackgroundTransparency=1 scroll.ScrollBarThickness=5","local scroll=Instance.new('ScrollingFrame',panel) scroll.Position=UDim2.fromOffset(100,40) scroll.Size=UDim2.fromOffset(245,195) scroll.BackgroundTransparency=1 scroll.ScrollBarThickness=5\nlocal function diminuirPagina(pagina) if pagina:IsA('Frame') then local escala=Instance.new('UIScale') escala.Scale=0.88 escala.Parent=pagina end end\nscroll.ChildAdded:Connect(diminuirPagina)")
trocar("local a=item(menu,'TextButton','Abracos',0,0,90,40)","local a=item(menu,'TextButton','Abracos',0,90,90,40)")
trocar("local j=item(menu,'TextButton','Jogador',0,45,90,40)","local j=item(menu,'TextButton','Jogador',0,0,90,40)")
trocar("local trollButton=item(menu,'TextButton','TROLL',0,90,90,40)","local trollButton=item(menu,'TextButton','TROLL',0,45,90,40)")
local iniciar,erro=loadstring(codigo)
if not iniciar then error(erro) end
iniciar()
