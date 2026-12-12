local t={}
for i=1,11 do t[i]=game:HttpGet("https://raw.githubusercontent.com/mafioso09876567890-bot/painel-abraco-brookhaven/main/keller_novo_parte_"..string.format("%02d",i)..".txt") end
loadstring(table.concat(t))()
