# Plano de produção

Horus decide produto. Codex implementa e executa verificações técnicas. Testes humanos e aceite final ficam com Horus e participantes a definir. Pontos relativos 1, 3, 5 e 8 medem esforço. P0 bloqueia a entrega da sprint, P1 pode ser replanejado.

**S0 · Referência** — demonstrar a navegação da primeira partida, escolher tecnologia e preparar S1. Depende do briefing e do editor. Exclui simulação. Evidência em ESTADO_DO_PROJETO.md.

## S1 · Jogar do início à revanche contra IA no Cais

**Situação em 23/12/2026** — BH-001 a BH-006 verificadas no Godot. BH-007 com APK assinado e instalado no POCO X7 Pro. QA15 em aberto para repetir em modo avião, vencer e reiniciar. [Resultados e demonstração](../RELATORIO_S1.md). Abertura com impulso cedo alterou o vencedor nas sequências testadas. Sem mudança de prioridade. Aceite físico antes de S2.

Inclui trio fixo, formas simples, habilidades e pausa. Exclui elenco extra, campanha e arte final. Depende de S0 e Godot. Entregar, perder por tempo e jogar novamente. Anexar APK se disponível.

|Tarefa|Prioridade|Pontos|Após|Regras e telas|Testes|
|---|---|---|---|---|---|
|[BH-001 · Simulação e rotas](../tarefas/BH-001.md)|P0|5|S0|R01 R02 T04|QA01, QA02|
|[BH-002 · Combate e posse](../tarefas/BH-002.md)|P0|5|BH-001|R02 R03 T05|QA03, QA04, QA05|
|[BH-003 · Relógio e resultado](../tarefas/BH-003.md)|P0|3|BH-002|R03 T07|QA06, QA07|
|[BH-004 · Habilidades do trio](../tarefas/BH-004.md)|P0|5|BH-003|R04 R05 T05|QA08, QA09, QA10|
|[BH-005 · Adversário e escolta](../tarefas/BH-005.md)|P0|5|BH-004|R07 T05|QA11, QA12|
|[BH-006 · Partida navegável](../tarefas/BH-006.md)|P0|5|BH-005|R01 R04 R08 T04 T05 T06 T07 T08|QA13, QA14|
|[BH-007 · Versão de teste offline](../tarefas/BH-007.md)|P0|3|BH-006|R03 T04 T05 T07|QA15|

**Revisão 0.1.1** — BH-006 passou a explicar os dois toques e o percurso do motor após relato de Horus. A versão do emulador foi atualizada. BH-007 aguarda o teste físico da atualização. Sem mudança de escopo ou regras.

## S2 · Mudar a estratégia na formação

Inclui seis robôs, combinações e espelhamento. Exclui campanha e progressão. Depende de S1 aceita. Vencer com uma segunda dupla e repetir do outro lado.

|Tarefa|Prioridade|Pontos|Após|Regras e telas|Testes|
|---|---|---|---|---|---|
|[BH-008 · Faísca, Fita e Broca](../tarefas/BH-008.md)|P0|8|BH-007|R06 R07 T05|QA16, QA17, QA18|
|[BH-009 · Seleção e equilíbrio](../tarefas/BH-009.md)|P0|5|BH-008|R01 R08 T03 T04 T08|QA19, QA20|

## S3 · Aprender na primeira missão e abrir Farol

Inclui história, treino, opções, arte e áudio. Exclui loja e conteúdo posterior ao capítulo 1. Depende de S2 aceita e direitos de uso. Completar capítulo, reabrir e recuperar progresso.

|Tarefa|Prioridade|Pontos|Após|Regras e telas|Testes|
|---|---|---|---|---|---|
|[BH-010 · Campanha e progresso](../tarefas/BH-010.md)|P0|8|BH-009|R08 T01 T02 T09 T10|QA21, QA22|
|[BH-011 · Identidade e aprendizado](../tarefas/BH-011.md)|P0|5|BH-010|R08 T05 T07 T10|QA23, QA24|

## S4 · Validar candidato Android

Inclui compatibilidade, desempenho, distribuição interna e ficha da loja. Exclui publicação pública. Depende de S3 aceita, SDK, aparelhos e assinatura para release. Instalar limpo, concluir partida e verificar pacote de distribuição.

|Tarefa|Prioridade|Pontos|Após|Regras e telas|Testes|
|---|---|---|---|---|---|
|[BH-012 · Qualidade Android](../tarefas/BH-012.md)|P0|5|BH-011|R04 T01 T05 T06 T10|QA25, QA26|
|[BH-013 · Candidata e loja](../tarefas/BH-013.md)|P0|3|BH-012|R08 T02 T05 T07|QA27|

Ao fechar cada sprint, registrar demonstração, evidências, falhas abertas, aprendizado e mudança de prioridade. Se apenas o APK estiver bloqueado por ferramentas, prosseguir com desenvolvimento independente mantendo o aceite Android em aberto.

## BH-006 e BH-007 · revisão 0.1.3

Atendida a solicitação de Horus para acompanhar ordens. Passo a passo como padrão, espera por alvo, resultado de cada especial e repetição visual gratuita. Preservado o modo Tempo real. Evidências no relatório da Sprint 1. Aceite de compreensão com Horus e QA15 físico offline em aberto.

BH-006/007 · 0.1.4. Disparo visível, dano, bloqueio e revisão sem custo validados. Pausa na perda de foco corrigida. Pendente QA15 físico completo e avaliação com Horus.
