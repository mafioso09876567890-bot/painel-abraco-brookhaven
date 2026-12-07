-- Loader V4: baixa as partes em ordem, concatena sem alterar e executa.
local base = "https://raw.githubusercontent.com/mafioso09876567890-bot/painel-abraco-brookhaven/main/"
local paths = {
    "comer_hashi_detalhado_v4_parte01.lua",
    "comer_hashi_detalhado_v4_parte02.lua",
    "comer_hashi_detalhado_v4_parte03.lua",
    "comer_hashi_detalhado_v4_parte04.lua",
    "comer_hashi_detalhado_v4_parte05.lua",
    "comer_hashi_detalhado_v4_parte06.lua",
    "comer_hashi_detalhado_v4_parte07.lua",
    "comer_hashi_detalhado_v4_parte08.lua",
    "comer_hashi_detalhado_v4_parte09.lua",
    "comer_hashi_detalhado_v4_parte10.lua",
    "comer_hashi_detalhado_v4_parte11.lua",
 }
local chunks = {}
for _, path in ipairs(paths) do
    local ok, contents = pcall(function() return game:HttpGet(base .. path) end)
    if not ok or type(contents) ~= "string" then
        error("Falha ao baixar parte V4: " .. path)
    end
    chunks[#chunks + 1] = contents
end
local source = table.concat(chunks)
local run, syntaxError = loadstring(source)
if not run then error(syntaxError) end
return run()
