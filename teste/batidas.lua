-- Batidas simuladas. Cada caso diz onde cada carro esta a cada instante (metros ao longo da pista e metros de lado)
-- e quando o servidor avisa a batida. O tempo 0 e o momento da batida.
math.randomseed( 20261222 )
local R = math.random
T.numero = 0

function T.limpa()
    T.numero = T.numero + 1
    T.agora = T.agora + 20000
    session.attributes.SessionStage = T.numero % 2 == 0 and "Race1" or "Race2"
    T.cb( Callback.SessionAttributesChanged, { "SessionStage" } )
    T.pagos, T.msgs, T.kicks, T.arquivo = {}, {}, {}, nil
end
function T.ev( nome, p, at )
    T.cb( Callback.EventLogged, { type = "Participant", name = nome, participantid = p, attributes = at or {} } )
end

-- raio nil = reta. Devolve x, z do mapa.
local function pista( raio, rumo )
    local c, s = math.cos( rumo ), math.sin( rumo )
    return function( ss, l )
        local x, z = l, ss
        if raio then local a = ss / raio; x, z = raio - ( raio - l ) * math.cos( a ), ( raio - l ) * math.sin( a ) end
        return x * c - z * s + 500, x * s + z * c - 300
    end
end

-- carros: { id, s = f(t), l = f(t), o = f(t) (para onde aponta) }; eventos: { t, nome, carro, atributos }; P = ms entre posicoes
function T.roda( carros, eventos, P, raio )
    local rumo = R() * 6.28
    local onde = pista( raio, T.zona and 0.7 or rumo )
    local t0 = T.agora + 5000
    local atraso, traco = {}, { raio = raio, carros = {}, chegou = {}, eventos = {} }
    for _, c in ipairs( carros ) do
        c.prox = t0 - 4000 + R( 0, P )
        c.lat = R( T.atraso[ 1 ], T.atraso[ 2 ] )           -- tempo da internet dele ate o servidor
        atraso[ c.id ] = c.lat
        local erro_ping = 0.9 + R() * 0.2
        session.members[ c.id ].attributes.Ping = T.sem_ping and 0 or math.floor( c.lat * 2 * erro_ping )
        if T.quer_traco then
            local pts = {}
            for k = 0, 110 do local tt = -2.5 + k * 0.05; pts[ #pts + 1 ] = string.format( c.o and "[%.2f,%.2f,%.0f]" or "[%.2f,%.2f]", c.s( tt ), c.l( tt ), c.o and c.o( tt ) ) end
            traco.carros[ #traco.carros + 1 ] = string.format( '{"id":%d,"atraso":%d,"pts":[%s]}', c.id, c.lat, table.concat( pts, "," ) )
        end
    end
    local feito = {}
    while T.agora < t0 + 9000 do
        T.agora = T.agora + 20
        for _, c in ipairs( carros ) do
            if T.agora >= c.prox then
                c.prox = c.prox + P + R( -( P // 6 ), P // 6 )
                local tt = ( T.agora - c.lat - t0 ) / 1000
                local x, z = onde( c.s( tt ), c.l( tt ) )
                local at = session.participants[ c.id ].attributes
                at.PositionX, at.PositionZ = math.floor( x * 1000 ), math.floor( z * 1000 )
                at.Speed = math.floor( math.abs( c.s( tt + 0.05 ) - c.s( tt - 0.05 ) ) / 0.1 * 3.6 )
                at.Orientation = c.o and math.floor( c.o( tt ) ) % 360 or 0
                T.cb( Callback.ParticipantAttributesChanged, c.id, { "PositionX", "PositionZ", "Speed" } )
                if T.quer_traco and tt >= -2.5 and tt <= 3 then
                    traco.chegou[ #traco.chegou + 1 ] = string.format( "[%d,%.2f,%.2f]", c.id, ( T.agora - t0 ) / 1000, tt )
                end
            end
        end
        for i, e in ipairs( eventos ) do
            if not feito[ i ] and T.agora >= t0 + e[ 1 ] * 1000 + ( atraso[ e[ 3 ] ] or 0 ) then
                feito[ i ] = true
                if T.quer_traco then
                    local at = e[ 4 ] or {}
                    traco.eventos[ #traco.eventos + 1 ] = string.format( '{"t":%.2f,"nome":"%s","carro":%d,"outro":%d,"forca":%d}',
                        e[ 1 ], e[ 2 ], e[ 3 ], at.OtherParticipantId or 0, at.CollisionMagnitude or 0 )
                end
                T.ev( e[ 2 ], e[ 3 ], e[ 4 ] )
            end
        end
        T.cb( Callback.Tick, 20 )
    end
    T.traco = traco
end
local roda = T.roda

local k = 1 / 3.6
local freada
local function anda( v, s0, v2 ) return function( t ) return s0 + ( t < 0 and v or v2 or v ) * k * t end end
local function reto( l ) return function() return l end end
-- vai de l0 ate l1 nos ultimos "dura" segundos antes da batida
local function vira( l0, l1, dura )
    return function( t )
        if t < -dura then return l0 elseif t < 0 then return l0 + ( t + dura ) / dura * ( l1 - l0 ) end
        return l1
    end
end
-- A batida pode ser avisada por um carro, pelo outro ou pelos dois, com forca parecida: e assim no servidor.
local function bat( t, a, b, f )
    local quem, e = R( 1, 3 ), {}
    if quem ~= 2 then e[ #e + 1 ] = { t, "Impact", a, { OtherParticipantId = b, CollisionMagnitude = f + R( -20, 20 ) } } end
    if quem ~= 1 then e[ #e + 1 ] = { t + 0.04, "Impact", b, { OtherParticipantId = a, CollisionMagnitude = f + R( -20, 20 ) } } end
    return e
end
local function junta( ... )
    local r = {}
    for _, x in ipairs{ ... } do for _, e in ipairs( x ) do r[ #r + 1 ] = e end end
    return r
end
local function muro( t, c, f ) return { t, "Impact", c, { OtherParticipantId = -1, CollisionMagnitude = f } } end
local function volta( t, c, dura, minimo ) return { t, "CutTrackEnd", c, { PenaltyValue = 0, PenaltyThreshold = minimo or 0, ElapsedTime = dura } } end
T.anda, T.reto, T.bat = anda, reto, bat

-- Anda a v km/h, freia "a" m/s2 nos ultimos "dura" segundos e chega em s0 no instante 0.
local function freia( v, a, dura, s0, v2 )
    return function( t )
        if t < -dura then return s0 - v * k * dura + a * dura * dura / 2 + v * k * ( t + dura ) end
        if t < 0 then return s0 + v * k * t - a * ( ( t + dura ) ^ 2 - dura * dura ) / 2 end
        return s0 + ( v2 and v2 * k or v * k - a * dura ) * t
    end
end
local function mais( d, f ) return function( t ) return d + f( t ) end end

-- Uma reta em que todos freiam perto do metro 3000. Doze carros passam antes, para o addon aprender.
-- Cada caso tem a sua pista, e o que foi aprendido fica no arquivo de uma sessao para a outra.
local ZONA = 3000
local conhecida = {}
local function na_reta( P, sem_ensinar )
    local id = T.cond * 1000 + T.caso
    T.zona = not sem_ensinar and ZONA or nil
    session.attributes.TrackId = id
    T.cb( Callback.SessionAttributesChanged, { "TrackId" } )
    if conhecida[ id ] or sem_ensinar then return end
    conhecida[ id ] = true
    T.limpa()
    local onde = pista( nil, 0.7 )
    local cs = {}
    for i = 1, 12 do
        cs[ i ] = { id = 9 + i, s = 2000 - i * 40, v = R( 165, 195 ) * k, lim = ZONA + R( -15, 15 ), a = R( 8, 12 ), l = R( -10, 10 ) / 10, prox = R( 0, P ) }
        cs[ i ].lat = R( T.atraso[ 1 ], T.atraso[ 2 ] )
        session.members[ 9 + i ].attributes.Ping = T.sem_ping and 0 or cs[ i ].lat * 2
        cs[ i ].fila = {}
    end
    for ms = 0, 36000, 20 do
        T.agora = T.agora + 20
        for _, c in ipairs( cs ) do
            if c.s > c.lim and c.v > 80 * k then c.v = c.v - c.a * 0.02 end
            if c.s < 3500 then
                c.s = c.s + c.v * 0.02
                if ms >= c.prox then
                    c.prox = c.prox + P
                    c.fila[ #c.fila + 1 ] = { ms + c.lat, c.s, c.v }
                end
            end
            local f = c.fila[ 1 ]
            if f and ms >= f[ 1 ] then
                table.remove( c.fila, 1 )
                local x, z = onde( f[ 2 ], c.l )
                local at = session.participants[ c.id ].attributes
                at.PositionX, at.PositionZ, at.Speed = math.floor( x * 1000 ), math.floor( z * 1000 ), math.floor( f[ 3 ] * 3.6 )
                T.cb( Callback.ParticipantAttributesChanged, c.id, { "PositionX", "PositionZ", "Speed" } )
            end
        end
        T.cb( Callback.Tick, 20 )
    end
    T.limpa()
end
T.na_reta, T.freia, T.mais = na_reta, freia, mais

-- O de tras (1) anda igual ate bater; o da frente (2) freia. Devolve os dois carros.
function freada( onde_comeca, opc )
    opc = opc or {}
    local v, a, dura = R( 150, 200 ), R( 80, 130 ) / 10, R( 8, 14 ) / 10
    local d = onde_comeca + v * k * dura - a * dura * dura / 2         -- onde os dois se tocam
    local depois = v - a * dura * 3.6
    return { { id = 1, s = mais( d, anda( v + ( opc.chega or 0 ), -4.4, depois ) ), l = opc.lado or reto( 0.2 ) },
        { id = 2, s = freia( v, a, dura, d, depois ), l = reto( 0 ), o = opc.gira and function( t ) return math.max( 0, math.min( 200, ( t + dura ) * 170 ) ) end } }, d, v, dura
end

T.freada = freada

-- nome, quem devia pagar, como e montada, true = caso em que se espera erro
T.casos = {
    { "Bateu atrás na reta", { [ 1 ] = true }, function( P )
        local v = R( 120, 240 )
        roda( { { id = 1, s = anda( v + R( 12, 40 ), -4.4, v ), l = reto( 0.3 ) }, { id = 2, s = anda( v, 0 ), l = reto( 0 ) } }, bat( 0, 1, 2, 500 ), P )
    end },
    { "Bateu atrás na curva", { [ 1 ] = true }, function( P )
        local v = R( 70, 120 )
        roda( { { id = 1, s = anda( v + R( 12, 30 ), -4.4, v ), l = reto( 0.4 ) }, { id = 2, s = anda( v, 0 ), l = reto( 0 ) } }, bat( 0, 1, 2, 500 ), P, R( 40, 120 ) )
    end },
    { "Mergulhou e passou sem encostar", {}, function( P )
        local v = R( 80, 130 )
        roda( { { id = 1, s = anda( v + R( 35, 60 ), -2, v + 25 ), l = reto( 2.4 ) }, { id = 2, s = anda( v, 0 ), l = reto( 0 ) } }, {}, P, R( 50, 150 ) )
    end },
    { "Mergulhou, encostou e o outro seguiu normal", {}, function( P )
        local v = R( 80, 130 )
        roda( { { id = 1, s = anda( v + R( 35, 60 ), -2, v + 8 ), l = reto( 2 ) }, { id = 2, s = anda( v, 0, v - 10 ), l = reto( 0 ) } }, bat( 0, 1, 2, 600 ), P, R( 50, 150 ) )
    end },
    { "Mergulhou e tirou o outro da pista", { [ 1 ] = true }, function( P )
        local v = R( 80, 130 )
        roda( { { id = 1, s = anda( v + R( 35, 60 ), -2, v ), l = reto( 2 ) }, { id = 2, s = anda( v, 0, v - 20 ), l = reto( 0 ) } },
            junta( bat( 0, 1, 2, 600 ), { { 0.7, "CutTrackStart", 2 }, volta( 3.5, 2, 2800 ) } ), P, R( 50, 150 ) )
    end },
    { "Mergulhou e fez o outro rodar", { [ 1 ] = true }, function( P )
        local v = R( 80, 130 )
        roda( { { id = 1, s = anda( v + R( 35, 60 ), -2, v ), l = reto( 2 ) }, { id = 2, s = function( t )
            if t < 0 then return v * k * t end
            local x = math.min( t, 1.2 ); return v * k * ( x - x * x / 2.6 ) + math.max( 0, t - 1.2 ) * 2
        end, l = reto( 0 ), o = function( t ) return math.max( 0, math.min( 180, t * 150 ) ) end } }, bat( 0, 1, 2, 600 ), P, R( 50, 150 ) )
    end },
    { "Fechou quem estava do lado", { [ 2 ] = true }, function( P )
        local v = R( 130, 220 )
        roda( { { id = 1, s = anda( v, -1 ), l = reto( 2 ) }, { id = 2, s = anda( v, 0 ), l = vira( -2.2, 0, 0.8 ) } }, bat( 0, 1, 2, 400 ), P )
    end },
    { "Lado a lado na curva, toque de disputa", {}, function( P )
        local v = R( 80, 150 )
        roda( { { id = 1, s = anda( v, -1 ), l = reto( 1.9 ) }, { id = 2, s = anda( v, 0 ), l = reto( 0 ) } }, bat( 0, 1, 2, 400 ), P, R( 60, 200 ) )
    end },
    { "Engavetamento: 1 bate em 2, que vai em 3", { [ 1 ] = true }, function( P )
        local v = R( 90, 150 )
        roda( { { id = 1, s = anda( v + R( 25, 45 ), -4.4, v ), l = reto( 0.2 ) }, { id = 2, s = anda( v, 0, v + 20 ), l = reto( 0 ) }, { id = 3, s = anda( v, 6.5 ), l = reto( 0 ) } },
            junta( bat( 0, 1, 2, 700 ), bat( 0.4, 2, 3, 450 ) ), P )
    end },
    { "Bateu atrás e o da frente foi no muro", { [ 1 ] = true }, function( P )
        local v = R( 120, 200 )
        roda( { { id = 1, s = anda( v + R( 15, 40 ), -4.4, v ), l = reto( 0.3 ) }, { id = 2, s = anda( v, 0 ), l = reto( 0 ) } },
            junta( bat( 0, 1, 2, 600 ), { { 0.5, "CutTrackStart", 2 }, muro( 1.4, 2, 900 ), volta( 4, 2, 3500 ) } ), P )
    end },
    { "Toque leve que tirou o outro da pista", { [ 1 ] = true }, function( P )
        local v = R( 120, 200 )
        roda( { { id = 1, s = anda( v + R( 12, 25 ), -4.4, v ), l = reto( 0.6 ) }, { id = 2, s = anda( v, 0 ), l = reto( 0 ) } },
            junta( bat( 0, 1, 2, 160 ), { { 0.6, "CutTrackStart", 2 }, muro( 1.5, 2, 1000 ), volta( 5, 2, 4400 ) } ), P )
    end },
    { "Voltou devagar para a pista na frente de outro", { [ 2 ] = true }, function( P )
        local v = R( 140, 200 )
        roda( { { id = 1, s = anda( v, -4.4, 70 ), l = reto( 0 ) }, { id = 2, s = anda( R( 45, 70 ), 0 ), l = vira( -5, 0.5, 1.6 ) } },
            junta( { { -3, "CutTrackStart", 2 }, volta( -0.9, 2, 2100, 5000 ) }, bat( 0, 1, 2, 900 ) ), P )
    end },
    { "Carro parado no meio da pista", {}, function( P )
        roda( { { id = 1, s = anda( R( 120, 180 ), -4.4, 30 ), l = reto( 0 ) }, { id = 2, s = anda( R( 0, 10 ), 0 ), l = reto( 0.3 ) } }, bat( 0, 1, 2, 900 ), P )
    end },
    { "Sozinho no muro, raspando três vezes", { [ 1 ] = true }, function( P )
        roda( { { id = 1, s = anda( 120, 0 ), l = reto( 0 ) } }, { muro( 0, 1, 800 ), muro( 0.7, 1, 700 ), muro( 1.5, 1, 900 ) }, P )
    end },
    { "Encostou na lateral traseira para o outro rodar", { [ 1 ] = true }, function( P )
        local v = R( 120, 180 )
        roda( { { id = 1, s = anda( v, -3 ), l = vira( 3.2, 1.7, 0.7 ) }, { id = 2, s = anda( v, 0 ), l = reto( 0 ) } },
            junta( bat( 0, 1, 2, 200 ), { { 0.6, "CutTrackStart", 2 }, muro( 1.6, 2, 900 ), volta( 5, 2, 4400 ) } ), P )
    end },
    { "Freou sem motivo no meio da reta", { [ 2 ] = true }, function( P )
        na_reta( P )
        roda( ( freada( R( 2300, 2800 ) ) ), bat( 0, 1, 2, 600 ), P )
    end },
    { "Freou sem motivo e o de trás desviou, mas pegou de lado", { [ 2 ] = true }, function( P )
        na_reta( P )
        roda( ( freada( R( 2300, 2800 ), { lado = vira( 0, 1.8, 0.5 ) } ) ), bat( 0, 1, 2, 500 ), P )
    end },
    { "Freou por causa de um acidente logo à frente", { [ 3 ] = true }, function( P )
        na_reta( P )
        local cs, d, v = freada( R( 2300, 2700 ) )
        local para = d + R( 60, 140 )
        cs[ 3 ] = { id = 3, l = vira( 0, 5, 1 ), o = function( t ) return math.max( 0, math.min( 250, ( t + 2.6 ) * 200 ) ) end,
            s = function( t ) if t < -2.6 then return para + v * k * ( t + 2.6 ) end return para + 12 * ( 1 - math.exp( -( t + 2.6 ) * 3 ) ) end }
        roda( cs, junta( { muro( -2.6, 3, 900 ) }, bat( 0, 1, 2, 600 ) ), P )
    end },
    { "Freou porque havia um carro lento à frente", {}, function( P )
        na_reta( P )
        local cs, d = freada( R( 2300, 2700 ) )
        cs[ 3 ] = { id = 3, l = reto( 0.5 ), s = mais( d, anda( R( 40, 70 ), R( 15, 45 ) ) ) }
        roda( cs, bat( 0, 1, 2, 600 ), P )
    end },
    { "Freou no ponto normal e o de trás não", { [ 1 ] = true }, function( P )
        na_reta( P )
        roda( ( freada( ZONA + R( -10, 10 ) ) ), bat( 0, 1, 2, 600 ), P )
    end },
    { "Freou 40 m antes do normal", { [ 1 ] = true }, function( P )
        na_reta( P )
        roda( ( freada( ZONA - 40 ) ), bat( 0, 1, 2, 600 ), P )
    end },
    { "O de trás já vinha rápido demais quando o outro freou", { [ 1 ] = true }, function( P )
        na_reta( P )
        roda( ( freada( R( 2300, 2800 ), { chega = R( 60, 80 ) } ) ), bat( 0, 1, 2, 700 ), P )
    end },
    { "Rodou sozinho na reta e foi atingido", {}, function( P )
        na_reta( P )
        roda( ( freada( R( 2300, 2800 ), { gira = true } ) ), bat( 0, 1, 2, 600 ), P )
    end },
    -- Daqui para baixo se espera que ele erre: a posicao dos carros nao conta a historia toda.
    { "Freou sem motivo onde ninguém tinha passado antes", { [ 2 ] = true }, function( P )
        na_reta( P, true )
        roda( ( freada( R( 2300, 2800 ) ) ), bat( 0, 1, 2, 600 ), P )
    end, true },
    { "Fechou o outro no meio da curva", { [ 2 ] = true }, function( P )
        local v = R( 80, 130 )
        roda( { { id = 1, s = anda( v, -1 ), l = reto( 2 ) }, { id = 2, s = anda( v, 0 ), l = vira( -2.2, 0, 0.8 ) } }, bat( 0, 1, 2, 400 ), P, R( 60, 150 ) )
    end, true },
}

local function js( s ) return '"' .. tostring( s ):gsub( '[\\"]', "\\%0" ):gsub( "%c", " " ) .. '"' end
for qual, c in ipairs( T.condicoes ) do
  if not T.so or T.so == qual then
    math.randomseed( 20261222 + qual )
    T.cond = qual
    T.atraso, T.sem_ping = { c.de, c.ate }, c.sem_ping
    local certo, total, inocentes = 0, 0, 0
    for numero, caso in ipairs( T.casos ) do
        T.caso = numero
        local ok, inoc, escapou = 0, 0, 0
        local injusto = { 0, 0, 0 }
        for n = 1, T.vezes do
            T.zona, session.attributes.TrackId = nil, 0
            T.cb( Callback.SessionAttributesChanged, { "TrackId" } )
            T.limpa()
            T.quer_traco = c.traco and n == 1
            caso[ 3 ]( c.P )
            local bom, ino = true, false
            for id = 1, 3 do
                local pagou = ( T.pagos[ id ] or 0 ) > 0
                if pagou and not caso[ 2 ][ id ] then ino, bom = true, false; injusto[ id ] = injusto[ id ] + 1 end
                if caso[ 2 ][ id ] and not pagou then escapou, bom = escapou + 1, false end
            end
            if bom then ok = ok + 1 end
            if ino then inoc = inoc + 1 end
            if T.quer_traco then
                local pg, ms, ln, dv = {}, {}, {}, {}
                for id = 1, 3 do if T.pagos[ id ] then pg[ #pg + 1 ] = '"' .. id .. '":' .. T.pagos[ id ] end end
                for _, m in ipairs( T.msgs ) do ms[ #ms + 1 ] = "[" .. m[ 1 ] .. "," .. js( m[ 2 ] ) .. "]" end
                for _, l in ipairs( T.salvo() ) do ln[ #ln + 1 ] = js( l ) end
                for id in pairs( caso[ 2 ] ) do dv[ #dv + 1 ] = id end
                T.primeiro = string.format( '"zona":%s,"devia":[%s],"dificil":%s,"raio":%s,"carros":[%s],"chegou":[%s],"eventos":[%s],"pagos":{%s},"msgs":[%s],"linhas":[%s]',
                    tostring( T.zona or "null" ), table.concat( dv, "," ), tostring( caso[ 4 ] == true ), tostring( T.traco.raio or "null" ), table.concat( T.traco.carros, "," ),
                    table.concat( T.traco.chegou, "," ), table.concat( T.traco.eventos, "," ), table.concat( pg, "," ), table.concat( ms, "," ), table.concat( ln, "," ) )
            end
        end
        if not caso[ 4 ] then certo, total, inocentes = certo + ok, total + T.vezes, inocentes + inoc end
        print( string.format( "CASO %s | %s%s | certo %d | inocente pagou %d (%s) | culpado escapou %d", c.nome, caso[ 4 ] and "* " or "", caso[ 1 ], ok, inoc, table.concat( injusto, "/" ), escapou ) )
        if c.traco then
            print( string.format( 'TRACO {"nome":%s,"certo":%d,"inocente":%d,"escapou":%d,"vezes":%d,%s}', js( caso[ 1 ] ), ok, inoc, escapou, T.vezes, T.primeiro ) )
        end
    end
    print( string.format( "TOTAL %s | certo %d de %d (%.0f%%) | com inocente pagando %d", c.nome, certo, total, certo / total * 100, inocentes ) )
  end
end
if T.regras and ( not T.so or T.so == 1 ) then T.regras() end
print( "TESTE FIM" )
