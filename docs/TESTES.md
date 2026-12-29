# Caderno de testes

Cada linha é um cenário independente. Injetar estado em fixtures só nos testes. Unidades alheias ao caso ficam fora de alcance. Usar tolerância de 0,001 unidade e igualdade exata para passos. A coluna Observado resume a execução S1. O traço indica cenários futuros.

|Caso|Tarefa|Ambiente|Preparação, ação e resultado esperado|Observado|
|---|---|---|---|---|
|QA01|BH-001|Godot sem interface|Motor neutro em (500,200), seis vivos e uma carga por lado no início.|PASSOU no runner|
|QA02|BH-001|Godot sem interface|Avançar 30 passos em reta livre com Pingo sem carga transportada. Percorrer 78 unidades. Repetir com entrada idêntica e comparar eventos e posições.|PASSOU no runner|
|QA03|BH-002|Godot sem interface|Dois tiros letais no mesmo passo derrubam ambos. Portador solta no local e renasce cheio exatamente 90 passos depois.|PASSOU no runner|
|QA04|BH-002|Godot sem interface|Dois rivais tocam juntos. Ambos recuam 48 e motor permanece neutro. Dois aliados empatados dão posse à menor vaga.|PASSOU no runner|
|QA05|BH-002|Godot sem interface|Pingo carregado percorre 54,6 unidades em 30 passos livres. Chega vivo à base e gera apenas um End.|PASSOU no runner|
|QA06|BH-003|Godot sem interface|Entrega no passo 1800 dá delivery. Só posse dá clock. Queda nesse passo sem coleta abre extra.|PASSOU no runner|
|QA07|BH-003|Godot sem interface|Motor livre aos 1800. Coleta em 1801 ou 2100 vence. Disputa simultânea em 2100 ou ausência de coleta dá draw. Passos extras não mudam o estado.|PASSOU no runner|
|QA08|BH-004|Godot sem interface|Sem uso, reserva vale 1 em 239 e 2 em 240 e 480. Cancelar, tocar fora ou confirmar alvo morto não gasta. Terceiro uso sem carga falha.|PASSOU no runner|
|QA09|BH-004|Godot sem interface|No passo 241 com duas cargas, Pingo em (500,100) avança até (500,200), coleta e no início do passo 242 reposicionar Rebite em (500,300) na fixture. Rebite o puxa até ela. No instante do puxão ambos ficam na ponta com motor e reserva zero. Repetir com Rebite em (320,300) e rejeitar pela esquina.|PASSOU no runner|
|QA10|BH-004|Godot sem interface|Pingo carregado não aceita alvo a 81. Muro ativo detém avanço frontal e tiro frontal, permite tiro traseiro e expira no passo de uso +75.|PASSOU no runner|
|QA11|BH-005|Godot sem interface|Alternar posse e verificar perseguição, escolta e retorno. Na primeira oportunidade legal de puxão que economize 60, IA usa uma carga.|PASSOU no runner|
|QA12|BH-005|Godot sem interface|Duas miras humanas diferentes sem comando confirmado produzem a mesma decisão rival. Reexecutar partida por comandos e conferir vencedor e eventos.|PASSOU no runner|
|QA13|BH-006|Editor e validação manual|Lutar inicia uma única partida. Tocar em Rebite mostra destino, custo e alvo. Voltar cancela sem custo, novo Voltar pausa. Após 5 s pausado nenhum contador muda.|PASSOU na automação desktop|
|QA14|BH-006|Editor e validação manual|Perder por tempo mostra portador correto. Fazer dez revanches. Cada uma inicia sem efeitos, com placar zerado, reserva 1 e sem sinais duplicados.|PASSOU na automação desktop|
|QA15|BH-007|Android|Executar suíte desde QA01. Em aparelho com modo avião, instalar APK, vencer e reiniciar sem conexão. Registrar modelo, versão e caminho do build.|PARCIAL no POCO, modo avião pendente|
|QA16|BH-008|Godot sem interface|Pulso em t não afeta em t+17. Em t+18 trava por 30 passos só os inimigos no raio.|—|
|QA17|BH-008|Godot sem interface|Cópia próxima ao motor atrai tiros e não coleta. Some com 35 de dano ou em t+120.|—|
|QA18|BH-008|Godot sem interface|Ambos usam o atalho. Em t+150 ocupante no meio vai à ponta de cima. Pedidos coincidentes não gastam.|—|
|QA19|BH-009|Editor e validação manual|Dois robôs bloqueiam Lutar. Três diferentes liberam. Quarto é recusado. Alternar rota e conferir nó inicial e rival preservado.|—|
|QA20|BH-009|Editor e validação manual|Executar 20 trios × 2 lados × 2 formações contra referência fixa com IA nos dois lados. Guardar 80 resultados e investigar divergências relativas.|—|
|QA21|BH-010|Editor e validação manual|Terminar treino e vencer missão abre próxima. Perder ou repetir não apaga progresso. Farol contém duas ligações extras. Partida rápida inicia com uma carga.|—|
|QA22|BH-010|Editor e validação manual|Reabrir preserva ajustes. Corromper cópia de teste recupera backup. Versão futura permanece intacta.|—|
|QA23|BH-011|Editor e validação manual|Em cada nova posse a caixa fala com legenda. Mudo mantém leitura. Redução remove flashes. Conferir créditos de cada arquivo.|—|
|QA24|BH-011|Editor e validação manual|Observar cinco iniciantes sem orientar a segunda combinação. Registrar contagens anônimas de causa entendida, segunda combinação e revanche espontânea. Anotar dificuldades sem presumir sucesso.|—|
|QA25|BH-012|Android|Em 16:9 pequeno e 20:9 com recorte conferir alvos, texto maior, toque duplo e botão Voltar. Perder foco com mira aberta cancela sem gasto e exige Continuar.|—|
|QA26|BH-012|Android|Medir dez partidas por aparelho. Comparar p95, memória e ritmo da simulação com metas. Reabrir após encerramento e verificar opções.|—|
|QA27|BH-013|Editor e validação manual|Registrar URLs e datas de consulta, versão e identificador confirmados. Verificar AAB com ferramenta oficial disponível e listar artefatos e pendências. Nenhuma chave ou credencial no controle de versão.|—|

## Registro de execução

Uma linha por execução, mantendo tentativas anteriores. Usar PASSOU, FALHOU ou BLOQUEADO. Incluir versão, ambiente, comando ou gestos, observado, caminho do log ou captura, divergência, gravidade e tarefa de correção. Falha de instalação, perda de save, resultado errado ou travamento impede candidata. Corrigir com reprodução automatizada quando possível e repetir suíte anterior. Nunca contar meta como medição.

### Sprint 1 · Windows · 23/12/2026

- BLOQUEADO na primeira execução de py -3 tools/work.py check por ausência do editor. PASSOU com Godot 4.8 e importação das imagens.
- PASSOU em godot --headless --path game --script res://tests/run.gd. Regressões incrementais de 2, 8, 15, 26, 29 e 33 verificações sem falhas nas rodadas correspondentes. [Saída final](../evidencias/S1.txt).
- PASSOU em godot --headless --path game -- --check e com janela e --capture. Revisão de [formação](../evidencias/formacao.png), [impulso](../evidencias/impulso.png), [guincho](../evidencias/guincho.png), [combate](../evidencias/combate.png) e [resultado](../evidencias/resultado.png). A validação de gestos é automatizada no desktop.
- FALHOU em BH-007, bloqueante para exportar, por falta do Build Tools 36.1.0. Nova tentativa FALHOU por cmdline-tools/latest. Teste direto de exportação FALHOU por ETC2/ASTC. Nova execução FALHOU por ícone ausente. Instalados pacotes, habilitada compressão e configurado o motor como ícone.
- PASSOU na repetição de py -3 tools/work.py apk, apksigner verify e zipalign. Aviso de ícone temático pendente de revisão no aparelho. QA15 BLOQUEADO, nenhum aparelho em adb devices -l. [Relatório e instruções](../RELATORIO_S1.md).

### Retomada QA15 · 23/12/2026

- PASSOU a repetição de py -3 tools/work.py check, 33 verificações da simulação e apksigner verify. POCO X7 Pro, 2412DPC0AG, Android 17 API 37, arm64-v8a. build/BattleHorus-debug.apk instalado via adb install -r com Success e iniciado por adb shell am start -W com Status ok.
- PASSOU a inspeção de formação, pausa, combate e derrota no aparelho. Capturas em evidencias/POCO. O modo avião estava desligado e o Wi-Fi ativo. BLOQUEADO o aceite completo de QA15 até instalação, vitória e reinício em modo avião no aparelho.

### Revisão 0.1.1 · 23/12/2026

QA13 e QA14, Windows, PASSOU. Em game/tests/flow.gd foram simulados cliques nos três botões. O primeiro toque manteve uma carga e a fila vazia. O segundo gerou um comando, consumiu uma carga e informou o efeito de cada habilidade. As dez revanches validaram explicitamente o título correspondente ao vencedor. BH_FLOW_OK e 33 verificações sem falha em [S1-011](../evidencias/S1-011.txt). Emulador Android 13 API 33, 1280 × 720, modo avião ligado, Wi-Fi desligado. ADB precisou aguardar o registro do emulador antes da instalação com -r. Conferir [relatório](../RELATORIO_S1.md) para os resultados. Validação de compreensão pelo jogador continua pendente.

## Regressão de comandos · 0.1.3

Em T04 deixar Passo a passo. Em T05 tocar no retrato azul, verificar relógio imóvel e reserva intacta. Confirmar um alvo, conferir o nome, efeito e débito único. Rever ação deve manter o snapshot completo. Continuar libera os passos. Verificar os três especiais e cancelamento. Aos 40 passos, Rebite sem aliado alinhado deve oferecer Esperar alvo. Na abertura sem outras ordens, a partida congela no passo 239, com Pingo disponível. Puxar Pingo traz o azul e deixa a caixa com o rival. Em Tempo real a mira deve permitir novos passos.

Executar tools/work.py check e Godot --headless --path game --script res://tests/tactics.gd. A segunda rotina compara 18 partidas com resultados esperados, incluindo derrotas. Os passos indicam tempo da simulação, sem contar pausas.

## Disparos · 0.1.4

No fluxo automatizado, deixar a IA pegar o motor com B1 no passo 478. Ver tiro antes de 489 mostra acerto de A2, dano 8 e 100 de vida restante. Antes de 521 mostra bloqueio do disparo de A1. Rever tiro deve preservar tempo, vida e carga. No Android, alternar entre jogo e início durante a revisão, voltar e verificar os três botões de pausa e o log do processo.
