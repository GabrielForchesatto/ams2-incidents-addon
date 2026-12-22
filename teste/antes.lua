-- Servidor de mentira: relogio, chat, expulsao e 24 pilotos. O addon de verdade roda em cima disto.
T = { agora = 1000000, chat = 0, pagos = {}, kicks = {}, todos = 0, msgs = {}, linhas = {}, realAll = SendChatToAll }
function RegisterCallback( f ) T.cb = f end
function EnableCallback() end
function GetServerUptimeMs() return T.agora end
function SendChatToMember( r, m )
    T.chat = T.chat + 1
    local p = m:match( "%+(%d+)" )
    if p then T.pagos[ r ] = ( T.pagos[ r ] or 0 ) + tonumber( p ); T.msg = m; T.msgs[ #T.msgs + 1 ] = { r, m } end
end
function SendChatToAll( m ) T.chat = T.chat + 1; T.todos = T.todos + 1; T.ultTodos = m end
function KickMember( r ) T.kicks[ #T.kicks + 1 ] = r end
function SavePersistentData() end
sanitize_name = function( n ) return n end      -- so a versao 1.0 usa
session = { members = {}, participants = {}, attributes = { SessionStage = "Practice1", SessionState = "Race", TrackId = 0 } }
for i = 1, 24 do
    session.members[ i ] = { name = "Piloto" .. i, steamid = 76561190000000000 + i, attributes = { Ping = 40 } }
    session.participants[ i ] = { id = i, attributes = { RefId = i, IsPlayer = 1, Name = "Piloto" .. i, State = "Racing",
        PositionX = 0, PositionY = 0, PositionZ = 0, Speed = 0, Orientation = 0, VehicleId = 7 } }
end
GetUtcUnixTime = function() return 1797942000 + T.agora // 1000 end
-- O addon avisa no registro em que arquivo esta gravando; o teste le o arquivo de verdade.
local escreve = print
print = function( ... )
    local nome = tostring( ( ... ) ):match( "gravando em (%S+)" )
    if nome then T.arquivo = nome else escreve( ... ) end
end
function T.salvo()
    local r, f = {}, T.arquivo and io.open( T.arquivo, "r" )
    if f then for l in f:read( "*a" ):gmatch( "[^\n]+" ) do r[ #r + 1 ] = l end f:close() end
    return r
end