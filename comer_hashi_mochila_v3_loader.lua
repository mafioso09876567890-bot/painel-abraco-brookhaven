-- Loader da cena local V3: baixa e reúne as partes na ordem publicada.
local base = "https://raw.githubusercontent.com/mafioso09876567890-bot/painel-abraco-brookhaven/main/"
local arquivos = {
    "comer_hashi_mochila_v3_parte01.lua",
    "comer_hashi_mochila_v3_parte02.lua",
    "comer_hashi_mochila_v3_parte03.lua",
    "comer_hashi_mochila_v3_parte04.lua",
    "comer_hashi_mochila_v3_parte05.lua",
    "comer_hashi_mochila_v3_parte06.lua",
    "comer_hashi_mochila_v3_parte07.lua",
    "comer_hashi_mochila_v3_parte08.lua",
}
local partes = {}
for i, arquivo in ipairs(arquivos) do
    local ok, conteudo = pcall(function()
        return game:HttpGet(base .. arquivo)
    end)
    if not ok or type(conteudo) ~= "string" then
        error("Não foi possível carregar " .. arquivo)
    end
    partes[i] = conteudo
end
local codigo = table.concat(partes)
local executar, erro = loadstring(codigo)
if not executar then
    error("Código V3 inválido: " .. tostring(erro))
end
return executar()
