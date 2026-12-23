# AMS2 Addon de Incidentes

[English](README.md) · Parte de [Ideias de AMS2 para a Reiza](https://github.com/GabrielForchesatto/ams2-ideas-for-reiza/blob/main/README.pt-BR.md)

Pontos de incidente para o servidor dedicado do Automobilista 2, cobrados só de quem causou a batida. É um addon Lua, sem programa para instalar.

## O que resolve

O evento `Impact` do servidor informa que dois carros se tocaram, mas não quem causou o contato, e a força registrada é parecida nos dois lados. O addon identifica o responsável pela trajetória dos carros nos segundos anteriores.

## Recursos

| Recurso | Descrição |
|---|---|
| **Culpa pela trajetória** | Reconhece batida por trás, mergulho, fechada, volta à pista em cima de outro carro e freada sem motivo |
| **Sem culpado claro, sem pontos** | Em caso de dúvida, nenhum piloto é cobrado |
| **Freada sem motivo** | Aprende onde cada modelo de carro costuma frear em cada pista e compara com a freada do momento |
| **Proteção de quem foi atingido** | Muro e saída de pista logo depois do contato não contam |
| **Compensação do ping** | Desconta o atraso da posição de cada carro |
| **Três modos** | Só anotar, avisar no chat, ou avisar e expulsar |
| **Registro por sessão** | Uma linha por acontecimento, em um arquivo por sessão |

### Resultado das simulações

Uma página anima cada batida simulada, com a versão anterior e a atual lado a lado. Na imagem, o carro 1 bate atrás do carro 2 na reta. A lista da esquerda mostra quantas das 40 repetições cada versão acertou (atual: 40, anterior: 18). Embaixo ficam os pontos cobrados: a versão anterior cobrou do carro 2, que foi atingido; a atual cobrou do carro 1.

![Batida simulada: versão nova e antiga lado a lado](docs/img/simulacoes.png)

Para ver as animações, baixe [`docs/simulacoes.html`](docs/simulacoes.html) e abra no navegador. O total de todos os casos:

23 tipos de incidente, 40 vezes cada, com velocidade, curva e atraso de internet sorteados.

| Condição | Decisões certas | Vezes em que um inocente pagou |
|---|---|---|
| Internet normal | 918 de 920 | 2 |
| Internet ruim | 920 de 920 | 0 |
| Internet muito ruim | 919 de 920 | 1 |
| Internet ruim, sem saber o ping | 913 de 920 | 4 |
| Uma posição a cada 500 ms | 909 de 920 | 9 |
| Uma posição por segundo | 777 de 920 | 95 |
| Primeira versão, internet normal | cerca de 25% | |

As regras foram ajustadas nesses mesmos casos. O addon ainda não foi testado numa corrida real.

## Sugestões para o jogo base

1. No evento `Impact`: quem bateu em quem, a velocidade relativa e a posição dos dois carros no momento do contato. A física do jogo sabe isso com exatidão; um addon precisa reconstruir.
2. Um contador de incidentes por piloto no próprio jogo, com limites definidos por quem organiza, como em outros simuladores.
3. Punições pela API Lua: drive-through, stop & go, tempo e bandeira preta. Hoje um addon só consegue mandar mensagem no chat ou expulsar.
4. A frequência com que a posição dos carros chega, documentada, ou um histórico dos últimos segundos que o addon possa pedir.
5. `SavePersistentData` em segundo plano, ou um aviso sobre o custo. Com um histórico grande, ele para o servidor.
6. Documentação do que o Lua restrito permite. Não estão disponíveis, por exemplo, `os.remove`, `os.rename`, criação de pastas e `coroutine`.

## Antes de começar: o servidor dedicado

O servidor dedicado é um aplicativo separado do jogo. Quem tem só o Automobilista 2 instalado não tem as pastas usadas aqui.

1. Na Steam, abra a **Biblioteca**, troque **Jogos** por **Ferramentas** no filtro da lista, procure **Automobilista 2 - Dedicated Server** e instale. São cerca de 16 MB.
2. Para abrir a pasta dele, clique com o botão direito no nome e escolha **Gerenciar › Explorar arquivos locais**. O padrão é `C:\Program Files (x86)\Steam\steamapps\common\Automobilista 2 - Dedicated Server`.
3. Ele vem sem o arquivo de configuração. Copie `config_sample\server_game_controlled.cfg` para a pasta principal e mude o nome para `server.cfg`. Nesse modelo, a pista é escolhida no lobby; em `server_rotate_events.cfg`, é o servidor que escolhe.

## Download

Em [Releases](https://github.com/GabrielForchesatto/ams2-incidents-addon/releases/latest):

- `sms_incidents-2.2.1.zip`: só o addon.
- `Source code (zip)`: o projeto inteiro, com o simulador e as amostras.

Não há .exe: quem roda o addon é o próprio servidor. Para ter uma tela com resultados e ajustes, use o [AMS2 Hub](https://github.com/GabrielForchesatto/ams2-hub).

## Instalar

1. Copie `lua\sms_incidents` para a pasta `lua` do servidor e crie a pasta `lua_output\sms_incidents`. O servidor não consegue criá-la.
2. No `server.cfg`: `enableLuaApi : true` e inclua `"sms_incidents"` em `luaApiAddons`. Reinicie o servidor.
3. Ele começa só anotando. Para mudar, copie [`amostras/ajustes.exemplo.txt`](amostras/ajustes.exemplo.txt) para `lua_output\sms_incidents\ajustes.txt` e troque o `modo`: `registrar`, `avisar` ou `punir` (avisa e expulsa). O addon relê o arquivo a cada 3 segundos, com o servidor ligado.

## Amostras

- [`amostras/2026-12-19_210500_race1.jsonl`](amostras/2026-12-19_210500_race1.jsonl): uma corrida simulada com 24 pilotos inventados. Cada linha é um acontecimento em JSON, com o motivo da decisão.
- [`amostras/pista_1016.txt`](amostras/pista_1016.txt): o que o addon aprende sobre os pontos de freada.

## Testar

Precisa do `lua53.exe` e do `lua53.dll` na pasta `teste`, do `lua-5.3.6_Win64_bin.zip` do projeto [LuaBinaries](https://sourceforge.net/projects/luabinaries/). Roda fora do servidor, sem rede. Leva cerca de um minuto.

```powershell
.\teste\rodar.ps1
.\teste\rodar.ps1 -Completo
```

## Bom saber

- Custo no teste com 24 carros e 60 batidas em um minuto: 0,15% do tempo, pior parada de 16 ms.
- Uma freada sem motivo num trecho que o addon ainda não conhece (menos de 8 passagens daquele modelo) continua sendo cobrada de quem bateu atrás.
- Os arquivos guardam o nome e o SteamID dos pilotos. Não publique os do seu servidor.
- Os textos do chat podem ser trocados nos ajustes.

## Licença

[MIT](LICENSE). Projeto da comunidade, sem ligação com a Reiza Studios. Automobilista 2 e as suas marcas pertencem aos seus donos.
