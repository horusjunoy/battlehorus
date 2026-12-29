# Interface · Android em paisagem

A cena game/main.tscn implementa T04 a T08 com a simulação do Cais. Abra com F6 ou execute o projeto. O resultado depende da partida. O mapa lógico usa a projeção da arte em referencias/ARTE.md e a inversa em game/input/field.gd. T01, T02, T03, T09 e T10 pertencem às etapas seguintes.

## Contrato comum

Em 1280 × 720 reserve topo de 112 para objetivo, tempo e placar, campo central de 1000 × 400 centralizado e rodapé até 720 para retratos, cargas e ação. Ajustar à área segura, preservar proporção e alinhar projeção inversa do toque. Preferir ampliar margens a esticar campo. Alvos físicos mínimos de projeto 48 dp, folga 8 dp, texto ampliável em 30%, foco visível, ordem de leitura de cima para baixo e nome acessível em cada botão. Azul circular e laranja quadrado com letras e nomes. Sempre combinar áudio com texto ou símbolo. Toque simples, sem arrasto obrigatório. Confirmar no soltar dentro do alvo inicial, ignorar segundo dedo. Voltar fecha primeiro a camada mais recente. Preservar escolhas ao retornar.

|ID e entrada|Hierarquia e texto|Gesto, retorno e exceção|Aceite e acesso|
|---|---|---|---|
|T01 · abrir S3|Marca, “Preparando Orla…”|Avançar sozinho a T02. Erro de dados mostra “Falha ao carregar” e “Tentar de novo”. Voltar sai.|Sem espera artificial ou clarão. Erro legível sem áudio.|
|T02 · início S3|“Battle Horus”, “Jogar”, “Campanha”, “Opções”|Toque abre T03, T09 ou T10. Voltar confirma “Sair do jogo?”|Jogar em primeiro foco, funciona em modo avião.|
|T03 · seleção S2|“Escolha 3 robôs”, contador, seis retratos, atributo e resposta, “Formar equipe”|Toque alterna, quarto mostra “Remova um robô primeiro”. Voltar a T02 ou sair na S2.|Só três distintos liberam avanço. Marcação com número e contorno.|
|T04 · formação S1|“Você é do time azul”, ida ao motor central e volta à base azul, arena, rival, rotas, “Lutar”|Na S2 tocar aliado alterna rota. S1 lista fixa, entrada direta. Voltar à seleção ou confirmar saída na S1.|Exibir os seis nomes, base própria indicada por seta. Sem relógio antes de Lutar.|
|T05 · combate S1|Tempo, placar, motor destacado, retratos e reserva “1/2”, “Pausa”|Retrato arma, alvo confirma. Voltar cancela ou pausa. Em prorrogação trocar objetivo por “Pegue o motor agora”.|Contorno do portador e direção de retorno sempre visíveis. Na formação, Passo a passo vem ativo. A mira pausa até confirmar, cancelar ou esperar um alvo. Rever ação repete a animação, Continuar libera a luta. Tempo real mantém a simulação na mira.|
|T06 · pausa S1|“Pausa”, “Continuar”, “Reiniciar”, “Sair da partida”|Continuar ou voltar retoma. Reiniciar confirma nova partida. Sair confirma retorno à formação. Perda de foco pausa sem retomada automática.|Foco inicial em Continuar. Congelar recarga, efeitos e sons.|
|T07 · fim S1|“Você venceu!”, “Você perdeu” ou “Empate”, placar, causa, dica, “Revanche”, “Formação”|Revanche passa por T08. Voltar abre T04. S3 oferece “Próxima missão” após vitória elegível.|Ler motivo antes da dica. Resultado não depende de cor.|
|T08 · revanche S1|“Mesmas equipes”, resumo de rotas em T04, “Lutar”|Reconstruir partida. Permitir editar na S2. Voltar segue T04.|Um toque para conferir e outro para lutar. Carga inicial restaurada.|
|T09 · campanha S3|“Ilhas de Orla”, missão atual, cadeado e requisito|Toque em missão aberta mostra fala e “Jogar”. Bloqueada informa “Vença a missão anterior”. Voltar ao início.|Ordem numérica, repetir sem perder progresso.|
|T10 · opções S3|“Som”, “Música”, “Reduzir efeitos”, “Texto maior”|Toque alterna e salva. Voltar ao início. Falha mostra “Ajuste válido nesta sessão”.|Estado escrito “Ligado” ou “Desligado”, persistente após reabrir.|

## Textos de T05 e T07

Na S1 o botão combina nome e ação. Toque no botão ou no nome azul da arena para selecionar sem gastar. O rodapé confirma a seleção, o topo orienta o segundo toque e o relógio continua. Pingo mostra a distância válida como linha amarela e permite Avançar na rota até a próxima curva ou o limite da habilidade. Muro oferece quatro direções de bloqueio por 2,5 s. Rebite mostra quem pode puxar, o destino e o motivo quando não há alvo válido. Os limites continuam no JSON. Mostrar a ação executada e o gasto só após Cast. A faixa do objetivo informa quem tem o motor e qual base busca. No fim identificar o time do jogador, a pontuação e a causa da decisão.

S2 em diante. Faísca “Paralisar por 1 s até 210”. Fita “Criar distração até 100”. Broca “Abrir passagem até 120”. Marcar destino, área e obstáculos. Se aliados se sobrepõem, apresentar lista por nome. Prioridade de bloqueio “Retorna em 3 s” com contagem, “Paralisado”, “Sem carga”, “Fora de alcance”, “Caminho bloqueado”. Oferecer “Cancelar”.

Resultado usa evento final real. Entrega “{nome} levou o motor à base azul/laranja.” Posse “{nome} estava com o motor aos 60 s”. Prorrogação “{nome} pegou o motor na morte súbita”. Empate “Ninguém pegou o motor nos 10 s extras”. Na derrota, se houve queda própria com portador, destacar local e sugerir escolta. Se perdeu na corrida, sugerir reservar impulso quando Pingo estiver disponível. Sem ele, sugerir concentrar dois robôs na rota de interceptação na S2. Nunca recomendar habilidade ausente.

T05 em 0.1.4 permite acompanhar o próximo tiro automático azul com Ver tiro. Com portador laranja, aguarda um tiro nele. Tocar nesse portador em jogo livre ou com Rebite selecionada também inicia o acompanhamento. Cancelar encerra a espera. Ao ocorrer o disparo, a tela indica atirador, alvo, dano ou bloqueio. Rever tiro só repete o desenho. Continuar retoma o combate.
