# A primeira entrega

Quem joga no celular em intervalos curtos deve conseguir explicar a derrota e ter uma ideia para a revanche. Experimento central — decidir quando gastar uma carga agora e quando guardar duas para uma jogada combinada. Partida rápida offline, sem evolução de atributos. Todos os valores são hipóteses de protótipo. A fonte dos números é game/data/regras.json.

## R01 · Preparar e deslocar

Paisagem, câmera fixa superior. Azul à esquerda, laranja à direita. S1 usa Pingo e Muro em cima e Rebite embaixo contra Pingo embaixo e os outros em cima. Exiba os dois lados. S2 permite três diferentes, inclusive todos na mesma rota. O rival fixa seu plano antes da escolha humana. Revanche mantém os dois planos e permite ao humano editar na S2.

Mundo lógico 1000 × 400, origem superior esquerda. Duas pistas horizontais entre x=80 e 920. Conexões verticais completas nos x do mapa. Base é a conexão inteira da extremidade própria. Nascer no nó da rota escolhida. Motor no meio da conexão central. Só centros nas linhas do grafo são válidos. Sobreposição permitida, separe ícones visualmente sem mudar colisões. Divida arestas em cada destino. Caminho mínimo por comprimento, empate pela rota escolhida e depois pela menor coordenada y. A formação determina a primeira saída até a primeira conexão interior, salvo mudança de posse. Nova vida segue a mesma regra enquanto neutro.

## R02 · Combate automático

Por passo de 1/30 s use posições fracionárias. Andar e atirar podem coexistir. Tiro instantâneo ao primeiro alvo válido com intervalo vencido, inclusive no primeiro passo. Priorizar cópia, portador, mais próximo, menor índice de vaga. Alcance euclidiano inclusivo e linha livre, definida por segmento inteiramente sobre pistas ou conexões ativas. Sem fogo amigo. Danos simultâneos, sem crítico, cura ou invulnerabilidade. Energia zero remove o robô, cancela efeitos pessoais, solta o motor na posição e agenda retorno com energia cheia e tiro pronto no passo da queda +90. Cópias e efeitos de chão já criados persistem até expirar.

|Robô|Energia|u/s|Dano|Alcance|Intervalo em passos|Especial e resposta|
|---|---:|---:|---:|---:|---:|---|
|Pingo|90|78|9|110|21|Impulso de 160 ou 80 carregado. Bloqueie a reta.|
|Muro|180|44|12|120|30|Escudo de 75 passos. Ataque por trás.|
|Rebite|105|54|8|150|24|Guincho de 240. Dobre a esquina.|
|Faísca|85|64|7|140|18|Pulso a 210. Disperse o trio.|
|Fita|100|58|8|120|21|Cópia a 100. Saia do alcance.|
|Broca|145|50|11|85|24|Atalho a 120. Use a passagem rival.|

## R03 · Motor e desfecho

Contato até 24 unidades pelo grafo, inclusive ao cruzar durante impulso ou guincho. Considere o percurso inteiro de cada sobrevivente no passo. Coleta ao fim do passo, velocidade ×0,70 a partir do próximo. Portador leva o motor até a própria base. Se cair, descarte contatos anteriores à queda e use apenas posições finais dos sobreviventes. Em disputa por times opostos no mesmo passo, motor fica solto, cada concorrente recua 48 pelo caminho para casa, sem nova coleta nesse passo. Entre aliados desempate pela distância final e depois vaga. Cópias nunca coletam. Ao chegar vivo à base com o motor, marque 1 e encerre.

Ordem por passo numerado desde 1. Expirar efeitos, renascer e repor cargas. Obter intenções a partir da mesma fotografia. Validar comandos, resolver proteções e terreno, controle, guinchos, impulsos, caminhada e tiros. Aplicar quedas, contatos, entrega e por último relógio. Deslocamento especial substitui caminhada do afetado. Rebite permanece parada no passo do puxão. No passo 1800 entrega precede posse, posse vence por tempo, neutro inicia prorrogação preservando tudo. Em 1801–2100 primeira coleta única vence imediatamente, inclusive no último passo. Sem coleta no fim, empate. Resultado único e imutável. Placar 1–0 ou 0–1 para qualquer vitória, 0–0 no empate.

## R04 · Comandos

Uma reserva por equipe. Começa com 1, soma 1 nos múltiplos de 240 passos, máximo 2, excesso perdido. Cada ativação custa 1, sem recarga individual. Um comando por equipe por passo, primeiro recebido. Armar é local. No modo padrão Passo a passo, suspender os passos durante a escolha e após aplicar a ordem. Esperar alvo libera a simulação até haver aliado válido para o guincho. Rever ação repete só a apresentação. No modo Tempo real a mira mantém o relógio ativo. Confirmar exige robô vivo e livre, carga e alvo ainda válido. Rejeitar sem custo e informar motivo. Toque projeta na linha válida mais próxima até 24 unidades. Fora dela, manter mira. Cancelar, trocar retrato ou pausar limpa prévia. Nenhum efeito altera retroativamente um comando válido do mesmo passo.

## R05 · Trio

- Pingo escolhe ponto diferente na mesma reta dentro do limite. Para no alvo ou na primeira barreira frontal rival, uma unidade antes. Alcance conferido ao lançar. Cruzar o motor não encurta o impulso em curso.
- Muro escolhe sentido ao tocar uma das setas cardeais. Escudo acompanha o centro, transversal de 120, metade para cada lado. Intercepta tiros e impulsos que cruzem o segmento vindo do semiplano dianteiro, inclusive com destino no centro. Desvia o tiro para fora sem dano. Laterais paralelas e costas passam. Reativar substitui direção e prazo. Guinchamento ignora escudo.
- Rebite seleciona outro aliado real, em reta livre até 240. Mostrar fantasma no centro dela. Transfere aliado e eventual carga de uma vez. Se a linha fechar antes da confirmação, recusar. Não atravessa esquinas.

## R06 · Expansão

- Faísca aponta ponto na pista, distância direta até 210. Após 18 passos imobiliza inimigos reais no raio direto de 75 por 30 passos, impedindo comandos, caminhada e tiros. Aviso com anel e som. Mantém posse, permite puxão e coleta passiva. Reaplicação renova prazo. Pulso já armado resolve após validar comandos simultâneos.
- Fita coloca cópia imóvel em pista até 100 em linha livre. Sem tiro ou habilidade. Dura 120 passos ou 35 de dano. Nova cópia substitui a anterior do mesmo dono.
- Broca toca na própria pista horizontal a até 120 em x. Criar ligação vertical entre pistas nesse x por 150 passos. Exigir distância mínima de 48 de qualquer ligação existente. Coincidência entre novos pedidos a menos de 48 cancela ambos sem custo. Ao fechar, projetar ocupantes e motor solto na ponta mais próxima, empate acima. Sem coleta no trecho removido. Recalcular rotas.

## R07 · Piloto automático e rival

Ambos usam o mesmo navegador. Neutro, avançar ao motor. Com posse, portador volta, aliado mais próximo acompanha 36 atrás pelo caminho percorrido, outro busca o inimigo mais próximo do portador. Sem inimigos vivos, ambos escoltam. Contra posse, o mais próximo persegue e os demais tentam o próximo nó na volta rival. Reavaliar a cada 6 passos ou mudança de posse. Desempatar por vaga.

IA decide especiais a cada 12 passos a partir do passo 12, usando somente estado público anterior e sua reserva. Primeiro pedido válido na ordem abaixo. Sem opção, poupar. Nunca consultar mira humana.
1. Puxar portador aliado se encurta a volta em pelo menos 60.
2. Impulsionar para entregar ou coletar se alcançar em reta.
3. Proteger portador sob linha de tiro com Muro entre ele e atirador, sem escudo ativo.
4. Paralisar dois oponentes no raio centrado em um deles, distrair atirador do portador com cópia no caminho ou abrir passagem que reduza em 80 a rota da equipe até o motor. Tentar nesta ordem, candidatos por vaga, depois por x crescente em unidades inteiras.

## R08 · Partida narrada e balanceamento

Exemplo de treino com posições preparadas. Aos 8 s, Pingo está em (500,100), Rebite em (320,300). Com duas cargas, desça até (500,200) para coletar. O guincho ainda não alcança pela esquina. Espere Pingo chegar à pista ou prepare o exercício com Rebite em (500,300) para puxar imediatamente. Se ela estiver atrás da defesa rival, a mesma ação pode custar a partida. No resultado mostre o último evento relevante e uma ação possível.

Em S2 rode os 20 trios contra a mesma referência em dois lados, alternando rotas. Compare tempo, empates, primeira posse e vitórias por lado. Investigue simetria se espelhar decisões mudar o vencedor relativo. Se a abertura automática repetir empates, varie formação antes de alterar dano. Registre amostra e versão. Em S3 observe sem dica se a pessoa combina escudo e impulso ou encontra outra dupla e pede revanche.
