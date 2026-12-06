local codigo=game:HttpGet("https://raw.githubusercontent.com/mafioso09876567890-bot/painel-abraco-brookhaven/main/iniciar_keller_v12.lua")
local antigo="https://raw.githubusercontent.com/mafioso09876567890-bot/painel-abraco-brookhaven/main/funcoes_carro_v12.lua"
local novo="https://raw.githubusercontent.com/mafioso09876567890-bot/painel-abraco-brookhaven/main/funcoes_carro_v13.lua"
local a,b=string.find(codigo,antigo,1,true)
assert(a and not string.find(codigo,antigo,b+1,true),"Keller v12 mudou")
codigo=string.sub(codigo,1,a-1)..novo..string.sub(codigo,b+1)
local iniciar,erro=loadstring(codigo)
assert(iniciar,erro)
iniciar()
