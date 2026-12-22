-- Gera uma sessao de exemplo com pilotos inventados: roda alguns casos do simulador, um depois do outro, na mesma corrida.
-- Uso: lua53.exe amostra.lua <pasta dos testes>, numa pasta com alvo.lua (copia do addon) e lua_output/sms_incidents/ajustes.txt.
local pasta = arg[ 1 ]
arg[ 2 ] = "99"                                  -- nenhuma condicao: so carrega os casos
dofile( pasta .. "/principal.lua" )

local nomes = { "Lobo Azul", "Carla Nogueira", "Beto Faísca", "M. Andrade", "Trovão 77", "Nina Prado", "J. Bastos", "Kart Velho",
    "T. Okada", "Dona Marta", "L. Siqueira", "Zé Freio", "Ana Torquato", "V. Meireles", "Gil Moraes", "Bia Tavares",
    "P. Lacerda", "Hélio Pista", "R. Caldas", "S. Bianchi", "O. Lemos", "Duda Rocha", "Tio Pneu", "C. Amaral" }
for i = 1, 24 do session.members[ i ].name = nomes[ i ] end
get_track_name_by_id = function() return "Interlagos GP" end
SendChatToMember = function() end

local comeca = T.limpa
repeat comeca() until session.attributes.SessionStage == "Race1"
T.limpa = function() T.agora = T.agora + 45000 end
T.cond, T.atraso, T.quer_traco = 1, { 10, 60 }, false

-- caso, e quem ocupa os carros 1, 2 e 3 nele
local corrida = { { 1, 4, 2 }, { 8, 6, 3 }, { 5, 5, 7 }, { 14, 9, 10 }, { 4, 12, 1 }, { 16, 8, 5 }, { 10, 5, 11 }, { 13, 2, 14 }, { 11, 5, 6 }, { 9, 7, 13, 15 },
    { 20, 4, 16 }, { 7, 3, 5 }, { 18, 12, 9, 5 }, { 12, 1, 8 }, { 6, 5, 4 }, { 24, 10, 6 }, { 1, 5, 12 }, { 14, 14, 3 } }
local original = {}
for i = 1, 24 do original[ i ] = session.members[ i ] end
for _, c in ipairs( corrida ) do
    T.caso = c[ 1 ]
    T.zona = nil
    -- Os tres carros do caso ficam com os pilotos escolhidos; os outros so passam pela reta.
    for carro = 1, 3 do session.members[ carro ] = original[ c[ carro + 1 ] or ( 20 + carro ) ] end
    T.limpa()
    T.casos[ c[ 1 ] ][ 3 ]( 100 )
end
comeca()
for _ = 1, 200 do T.agora = T.agora + 20; T.cb( Callback.Tick, 20 ) end
