-- Painel transparente V5: carrega partes publicadas no mesmo repositorio
local base = "https://raw.githubusercontent.com/mafioso09876567890-bot/painel-abraco-brookhaven/main/"
local parts = {}
for i=1,11 do
    parts[i] = game:HttpGet(base .. string.format("troll_player_transparente_v5_p%02d.txt", i))
end
loadstring(table.concat(parts))()
