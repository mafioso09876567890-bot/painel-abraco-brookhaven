local t={}
for i=1,5 do
 local u="https://raw.githubusercontent.com/mafioso09876567890-bot/painel-abraco-brookhaven/main/painel_verde_parte"..string.format("%02d",i)..".lua"
 t[i]=assert(loadstring(game:HttpGet(u)))()
end
assert(loadstring(table.concat(t)))()
