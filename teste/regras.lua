-- O que nao depende de quem tem a culpa: avisos, expulsao, volta a sala, ajustes ao vivo, arquivo salvo e peso.
function T.regras()
    local ev, roda = T.ev, T.roda
    local function passa( ms ) local f = T.agora + ms; while T.agora < f do T.agora = T.agora + 20; T.cb( Callback.Tick, 20 ) end end
    local function limpa() T.limpa(); passa( 3000 ); T.pagos, T.kicks, T.chat, T.todos = {}, {}, 0, 0 end
    local function muro( id ) ev( "Impact", id, { OtherParticipantId = -1, CollisionMagnitude = 900 } ); passa( 7000 ) end
    local function ajuste( s ) local f = io.open( "lua_output/sms_incidents/ajustes.txt", "w" ); f:write( s .. "#fim\n" ); f:close(); passa( 3100 ) end
    local function diz( n, ok, x ) print( string.format( "REGRA %-52s %s %s", n, ok and "PASSOU" or "FALHOU", x or "" ) ) end
    local function posicao( c, x ) local at = session.participants[ c ].attributes; at.PositionX = x; at.Speed = 100; T.cb( Callback.ParticipantAttributesChanged, c, { "PositionX" } ) end
    local function tem( trecho ) for _, l in ipairs( T.salvo() ) do if l:find( trecho, 1, true ) then return l end end end
    T.atraso, T.sem_ping, T.quer_traco = { 10, 60 }, nil, false

    ajuste( "modo=punir\ndegrau=7|aviso|AVISO {piloto}: {total}/{limite}\ndegrau=9|expulsar|{piloto} {total} sera expulso\n" )
    limpa(); muro( 5 ); muro( 5 )
    diz( "ajuste ao vivo; 6 pontos, nenhum aviso", T.pagos[ 5 ] == 6 and T.todos == 0, T.msg )
    muro( 5 )
    diz( "9 pontos: aviso e expulsao apos 5 s", #T.kicks == 1 and T.kicks[ 1 ] == 5 and T.todos == 2, T.ultTodos )

    local m, p = session.members[ 5 ], session.participants[ 5 ]
    session.members[ 5 ], session.participants[ 5 ] = nil, nil
    T.cb( Callback.ParticipantRemoved, 5 ); T.cb( Callback.MemberLeft, 5 ); passa( 1000 )
    session.members[ 77 ], p.attributes.RefId, session.participants[ 30 ] = m, 77, p
    T.cb( Callback.MemberJoined, 77 ); T.kicks, T.pagos = {}, {}
    muro( 30 )
    diz( "saiu, voltou com outro numero: pontos continuam", T.msg:find( "total 12/9", 1, true ) ~= nil and T.kicks[ 1 ] == 77, T.msg )
    session.members[ 5 ], p.attributes.RefId, session.participants[ 5 ] = m, 5, p
    session.members[ 77 ], session.participants[ 30 ] = nil, nil

    local function estado( s ) session.attributes.SessionState = s; T.cb( Callback.SessionAttributesChanged, { "SessionState" } ) end
    estado( "Lobby" ); estado( "Race" ); passa( 300 ); T.pagos = {}
    muro( 5 )
    diz( "voltou para o lobby: zera na mesma fase", T.msg:find( "total 3/9", 1, true ) ~= nil, T.msg )

    limpa(); ev( "Impact", 1, { OtherParticipantId = 2, CollisionMagnitude = 900 } ); passa( 3000 )
    diz( "sem posicao dos carros: ninguem paga", T.chat == 0 )
    limpa(); session.participants[ 3 ].attributes.State = "InPits"; muro( 3 )
    diz( "nos boxes nao conta", not T.pagos[ 3 ] ); session.participants[ 3 ].attributes.State = "Racing"
    limpa(); session.participants[ 2 ].attributes.IsPlayer = 0
    roda( { { id = 1, s = T.anda( 180, -4.4, 150 ), l = T.reto( 0 ) }, { id = 2, s = T.anda( 150, 0 ), l = T.reto( 0 ) } }, T.bat( 0, 2, 1, 500 ), 100 )
    diz( "bateu atras de carro da IA: jogador paga", T.pagos[ 1 ] == 2 and not T.pagos[ 2 ], T.msg ); session.participants[ 2 ].attributes.IsPlayer = 1
    limpa(); ev( "CutTrackStart", 4 ); passa( 1500 ); ev( "CutTrackEnd", 4, { PenaltyValue = 0, PenaltyThreshold = 0, ElapsedTime = 1500 } ); passa( 2000 )
    diz( "saida de pista sozinho: 1 ponto", T.pagos[ 4 ] == 1, T.msg )
    estado( "PostRace" ); T.pagos = {}; muro( 4 )
    diz( "depois da bandeirada nao conta", not T.pagos[ 4 ] ); session.attributes.SessionState = "Race"

    -- arquivo salvo sozinho
    ajuste( "modo=registrar\ndegrau=2|expulsar|x\n" )
    limpa(); muro( 6 )
    diz( "modo registrar: sem chat e sem expulsar", T.chat == 0 and #T.kicks == 0 )
    diz( "modo registrar: mesmo assim salva o incidente", tem( '"tipo":"muro"' ) ~= nil, tem( '"tipo":"muro"' ) )
    T.limpa()
    for i = 1, 12 do posicao( 7, i * 3000 ); posicao( 8, i * 3000 + 9000 ); passa( 100 ) end
    local sem = T.arquivo
    session.attributes.SessionStage = "Warmup"; T.cb( Callback.SessionAttributesChanged, { "SessionStage" } ); T.arquivo = sem
    diz( "corrida sem incidente tambem fica salva", #T.salvo() == 2 and tem( '"tipo":"fim"' ) ~= nil, tem( '"tipo":"fim"' ) )
    T.limpa()
    session.members[ 9 ].name = 'Zé "Barra\\" 9'; muro( 9 )
    diz( "nome com aspas e acento vira JSON certo", tem( '"piloto":"Zé \\"Barra\\\\\\" 9"' ) ~= nil, tem( '"muro"' ) ); session.members[ 9 ].name = "Piloto9"

    ajuste( "modo=avisar\ndegrau=9999|aviso|x\n" )
    limpa(); for i = 1, 24 do ev( "Impact", i, { OtherParticipantId = -1, CollisionMagnitude = 900 } ) end; passa( 20000 ); T.chat = 0
    session.attributes.SessionStage = "Qualifying"
    local a = os.clock(); T.cb( Callback.SessionAttributesChanged, { "SessionStage" } ); local ms = ( os.clock() - a ) * 1000; passa( 5000 )
    diz( "fim de sessao com 24 pilotos: uma mensagem", T.chat == 1, string.format( "%.1f ms, %s", ms, tostring( T.ultTodos ) ) )

    -- onde se freia
    local function existe( nome ) local f = io.open( "lua_output/sms_incidents/" .. nome, "r" ); if not f then return nil end local x = f:read( "*a" ); f:close(); return x end
    local function troca_pista( id ) session.attributes.TrackId = id; T.cb( Callback.SessionAttributesChanged, { "TrackId" } ) end
    local function fase( f ) session.attributes.SessionStage = f; T.cb( Callback.SessionAttributesChanged, { "SessionStage" } ) end
    T.caso = 99; T.na_reta( 100 ); session.participants[ 2 ].attributes.VehicleId = 8; T.pagos = {}
    roda( ( T.freada( 2500 ) ), T.bat( 0, 1, 2, 600 ), 100 )
    diz( "freada de um modelo que ainda nao passou ali: vale quem bateu atras", T.pagos[ 1 ] == 2 and not T.pagos[ 2 ], T.msg )
    session.participants[ 2 ].attributes.VehicleId = 7; T.limpa()
    roda( ( T.freada( 2500 ) ), T.bat( 0, 1, 2, 600 ), 100 )
    diz( "mesma freada com modelo conhecido: paga quem freou", T.pagos[ 2 ] == 2 and not T.pagos[ 1 ], T.msg )
    T.zona = nil; troca_pista( 5000 ); fase( "Practice1" ); passa( 1000 ); T.arquivo, T.chat = nil, 0      -- o resumo da corrida anterior sai antes
    for i = 1, 40 do posicao( 7, i * 3000 ); passa( 100 ) end
    passa( 7000 ); fase( "Qualifying" )
    local x = existe( "pista_5000.txt" ) or ""
    diz( "treino sem pontos tambem ensina a pista", x:find( "carro=7", 1, true ) ~= nil and x:find( "#fim", 1, true ) ~= nil and not T.arquivo and T.chat == 0 )
    ajuste( "modo=avisar\nmergulho_so_prejuizo=0\n" ); T.limpa()
    for _, c in ipairs( T.casos ) do if c[ 1 ] == "Mergulhou, encostou e o outro seguiu normal" then c[ 3 ]( 100 ) end end
    diz( "ajuste: mergulho com toque volta a valer ponto", T.pagos[ 1 ] == 2, T.msg ); ajuste( "mergulho_so_prejuizo=1\n" )
    local g = { "carro=7" }
    for i = 1, 3000 do g[ #g + 1 ] = string.format( "%d 150 20 100.5 80.2", 8000000 + i ) end
    local f = io.open( "lua_output/sms_incidents/pista_6000.txt", "w" ); f:write( table.concat( g, "\n" ), "\n#fim\n" ); f:close()
    fase( "Race1" ); local b = os.clock(); troca_pista( 6000 ); local le = ( os.clock() - b ) * 1000
    for i = 1, 40 do posicao( 7, i * 3000 ); passa( 100 ) end
    passa( 7000 ); b = os.clock(); fase( "Race2" )
    diz( "mapa de uma pista de 30 km (3000 quadrados)", true, string.format( "le em %.0f ms, salva em %.0f ms, so na troca de sessao", le, ( os.clock() - b ) * 1000 ) )
    troca_pista( 0 )

    -- peso: 24 carros a 50 atualizacoes por segundo durante 60 s, com 1 batida por segundo
    local antes, n, pior = os.clock(), 0, 0
    for i = 1, 3000 do
        T.agora = T.agora + 20
        local b = os.clock()
        for c = 1, 24 do posicao( c, session.participants[ c ].attributes.PositionX + 900 ); n = n + 1 end
        if i % 50 == 0 then local x = 1 + ( i // 50 ) % 23; ev( "Impact", x, { OtherParticipantId = x + 1, CollisionMagnitude = 600 } ) end
        T.cb( Callback.Tick, 20 )
        pior = math.max( pior, ( os.clock() - b ) * 1000 )
    end
    local s = os.clock() - antes
    print( string.format( "PESO 60 s de corrida, 24 carros, 60 batidas: %.0f ms no total (%.2f%%), pior volta %.0f ms, %d posicoes, memoria %d KB",
        s * 1000, s / 60 * 100, pior, n, math.floor( collectgarbage( "count" ) ) ) )
end
