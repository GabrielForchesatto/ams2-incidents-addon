-- de..ate = tempo (ms) da internet de cada piloto ate o servidor, sorteado para cada um; P = ms entre uma posicao e outra.
T.vezes = 40
T.condicoes = {
    { nome = "internet normal", de = 10, ate = 60, P = 100, traco = true },
    { nome = "internet ruim", de = 10, ate = 150, P = 100 },
    { nome = "internet muito ruim", de = 10, ate = 300, P = 100 },
    { nome = "ruim e sem saber o ping", de = 10, ate = 150, P = 100, sem_ping = true },
    { nome = "normal, posicao a cada 500 ms", de = 10, ate = 60, P = 500 },
    { nome = "normal, posicao a cada 1 s", de = 10, ate = 60, P = 1000 },
}
