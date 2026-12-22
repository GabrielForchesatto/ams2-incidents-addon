-- Roda os testes no Lua 5.3 avulso, imitando o que o servidor oferece aos addons.
-- Uso: lua53.exe principal.lua <pasta dos testes> <numero da condicao>, na pasta com alvo.lua.
local carrega, pasta, so = loadfile, arg[ 1 ], tonumber( arg[ 2 ] )
Callback = setmetatable( {}, { __index = function( _, k ) return k end } )
-- Pesos que a versao 1.0 usava; as novas leem os delas em ajustes.txt.
local guardado = { data = {}, config = {
    magnitude_thresholds = { contact_min = 300, wall_hit_min = 550, heavy_contact_min = 800 },
    incident_points = { offtrack = 1, contact = 2, wall_hit = 3, heavy_contact = 4 },
    steps = { { at = 9999, type = "chat_all", message = "x" } } } }
function table.list_to_set( l ) local r = {} for _, v in ipairs( l ) do r[ v ] = true end return r end      -- a 1.0 usa
-- O servidor nao oferece estas funcoes: se o addon usar alguma, o teste tem de falhar.
load, loadfile, dofile, coroutine, rawget, os.remove, os.rename = nil, nil, nil, nil, nil, nil, nil
for _, nome in ipairs{ "antes", "condicoes", "alvo", "regras", "batidas" } do
    local f, erro = carrega( nome == "alvo" and "alvo.lua" or pasta .. "/" .. nome .. ".lua" )
    if not f then error( erro ) end
    if nome == "batidas" then T.so = so end
    f( guardado )
end
