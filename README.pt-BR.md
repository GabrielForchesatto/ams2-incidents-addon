# AMS2 Addon de Incidentes

[English](README.md) · Parte de [Ideias de AMS2 para a Reiza](https://github.com/GabrielForchesatto/ams2-ideas-for-reiza/blob/main/README.pt-BR.md)

Pontos de incidente para o servidor dedicado do Automobilista 2, cobrados só de quem causou a batida. É um addon Lua, sem programa para instalar.

## Como começou

Quem já entrou num lobby aberto conhece a primeira curva. Eu queria que no meu servidor o piloto percebesse logo que ali existe regra: bateu, soma ponto; somou demais, sai.

Liguei a primeira versão em maio. Em três meses ela anotou 21.151 incidentes, e esse arquivo mostrou dois defeitos. Em cerca de 1.235 batidas, os dois pilotos tinham sido punidos: o servidor diz com que força dois carros se tocaram, mas a força é quase igual dos dois lados, então quem levava a batida pagava junto. E cada incidente regravava o histórico inteiro, o que parava o servidor por uns 230 ms. Toda batida virava também uma parada do servidor.

A versão nova volta aos segundos antes do contato. Quem vinha mais rápido por trás? Quem mudou de linha? Quem voltou para a pista em cima de alguém? A freada sem motivo deu mais trabalho, porque frear cedo, sozinho, não é crime. O addon precisou aprender onde cada modelo de carro costuma frear em cada pista para poder dizer que alguém freou 80 metros antes da hora.

Quando não dá para saber, ninguém paga. Prefiro deixar passar uma a punir quem foi atingido.

## O que ele faz

| O quê | Por quê |
|---|---|
| **Culpa pela trajetória**: guarda os últimos segundos da posição de cada carro e decide quem bateu atrás, mergulhou, fechou a porta, voltou para a pista em cima de alguém ou freou sem motivo | A força da batida não diz quem causou; o caminho dos dois carros diz |
| **Na dúvida, ninguém paga** | Uma punição injusta é pior do que uma que passou batida |
| **Freada sem motivo**: aprende onde cada modelo de carro costuma frear em cada pista | Quem freia forte 80 m antes do ponto normal, com a pista livre à frente, é quem causou a batida |
| **A vítima não paga** o muro ou a saída de pista logo depois de ser atingida | Ser atingido já custa a corrida. Não deveria custar pontos também |
| **Desconto do ping** | O servidor recebe a posição de cada carro com um atraso diferente |
| **Três modos**: só anotar, avisar no chat, avisar e expulsar | O organizador confere as decisões por algumas corridas antes de deixar punir |
| **Uma linha por acontecimento** num arquivo por sessão | Gravar um incidente não para mais o servidor |

### Resultado das simulações

Fiz uma página que anima cada batida simulada, com a versão antiga e a nova lado a lado. Na imagem, o carro 1 bate atrás do carro 2 na reta. A lista da esquerda mostra quantas das 40 repetições cada versão acertou (nova: 40, antiga: 18). Embaixo, quem pagou: a versão antiga cobrou do carro 2, a vítima; a nova cobrou do carro 1.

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

As regras foram ajustadas nesses mesmos casos, então a corrida de verdade continua sendo o teste que vale. Ele ainda não foi feito.

## O que a Reiza poderia levar para o jogo base

1. No evento `Impact`: quem bateu em quem, a velocidade relativa e a posição dos dois carros no momento do contato. A física do jogo sabe isso com exatidão; um addon precisa reconstruir.
2. Um contador de incidentes por piloto no próprio jogo, com limites definidos por quem organiza, como em outros simuladores.
3. Punições pela API Lua: drive-through, stop & go, tempo e bandeira preta. Hoje um addon só consegue mandar mensagem no chat ou expulsar.
4. A frequência com que a posição dos carros chega, documentada, ou um histórico dos últimos segundos que o addon possa pedir.
5. `SavePersistentData` em segundo plano, ou um aviso sobre o custo. Com um histórico grande, ele para o servidor.
6. Documentação do que o Lua restrito permite. Descobri por tentativa que faltam `os.remove`, `os.rename`, criar pastas e `coroutine`.

## Download

Em [Releases](https://github.com/GabrielForchesatto/ams2-incidents-addon/releases/latest):

- `sms_incidents-2.2.zip`: só o addon.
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
