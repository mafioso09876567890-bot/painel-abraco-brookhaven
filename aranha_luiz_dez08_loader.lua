local t={}
local base='https://raw.githubusercontent.com/mafioso09876567890-bot/painel-abraco-brookhaven/main/aranha_luiz_dez08_parte'
for i=1,9 do
 local ok,part=pcall(function() return game:HttpGet(base..string.format('%02d',i)..'.txt') end)
 if not ok or type(part)~='string' or #part==0 then error('Nao consegui carregar painel Homem-Aranha, parte '..i) end
 t[#t+1]=part
end
local f,e=loadstring(table.concat(t))
if not f then error('Nao consegui montar o painel: '..tostring(e)) end
f()
