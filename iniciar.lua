local t={}
for i=1,12 do
 t[i]=game:HttpGet(('https://raw.githubusercontent.com/mafioso09876567890-bot/painel-abraco-brookhaven/main/trecho%02d.txt'):format(i))
end
loadstring(table.concat(t))()
