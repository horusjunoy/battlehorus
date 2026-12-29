# Arquitetura proposta · ADR 01

Adotar Godot 4.8 estável, GDScript tipado e renderizador Compatibility neste projeto novo. O ambiente executa essa versão sem interface e o protótipo só precisa de desenho 2D, controles e simulação pequena. Unity 2D com C# aproveitaria a experiência de Horus e faria sentido com código ou pipeline Unity já disponível. Aqui não foi localizado editor Unity nem base reutilizável. Se houver projeto existente no destino, preservar seus arquivos e registrar a decisão de integração antes de migrar qualquer coisa.

## Separação dentro de game/

- data/regras.json concentra números, mapas e elenco. Carregar uma vez, validar versão, tipos, limites e referências. Números de passos são inteiros. Rejeitar dados ausentes com erro em T01. Sem duplicar balanceamento nos nós.
- sim/ usa RefCounted, sem Node, relógio externo, tween ou chamadas de interface. Match.new(config, plans) cria estado isolado. step(commands) avança um passo e devolve eventos em ordem. snapshot() devolve cópia profunda. graph.gd resolve caminhos e contatos. skills.gd oferece preview(state, command) e valida de novo na execução. outcome.gd encerra uma vez.
- ai/ recebe apenas snapshot público, plano e recursos próprios. decide(view) retorna comando ou null. Motor comum de deslocamento para ambos. Sem aleatoriedade em S1.
- input/ traduz toque em coordenada lógica usando transformação inversa da câmera. Control consome HUD antes da arena. Uma fila por equipe. Armar e cancelar não entram no replay.
- main.gd controla os estados de TELAS e estende view/cais.gd. O replay fica em memória na propriedade replay de Match. A formação fixa, os intervalos da IA e as distâncias de escolta estão em lanes e pilot no JSON. Usar _physics_process a 30 Hz configurados no projeto, um step por chamada ativa. Interpolar só desenho. No modo guiado, main.gd suspende advance durante a mira e a revisão do evento Cast. A interface anima uma cópia com origem visual e posse anterior, sem reinjetar o comando. A espera explícita por aliado libera advance até a primeira prévia válida. Pausa local ignora passos, descarta comandos pendentes e mantém UI ativa. Ao sair destruir partida e desconectar sinais.
- view/ desenha snapshots e consome eventos. audio/ escuta eventos uma vez por (match_id,seq). storage/ guarda progresso e opções em user://orla.json. Nada de rede, login ou telemetria externa.

## Contratos mínimos

Exemplo de plano e comando. O índice de vaga é local à equipe, de 0 a 2. IDs A0–A2 e B0–B2 são estáveis. Usar chaves ASCII e texto traduzido na apresentação.

```json
{"team":"A","slots":[["pingo",0],["muro",0],["rebite",1]]}
{"tick":241,"team":"A","actor":"A2","skill":"hook","target":{"unit":"A0"}}
```

dash, pulse, copy e tunnel recebem target.point [x,y]. shield recebe target.dir [±1,0] ou [0,±1]. hook recebe target.unit. Validar equipe, habilidade, passo atual, limites, recursos e estado. Respostas aceitas geram Cast, recusas geram Rejected com reason entre dead, stunned, empty, blocked, range, target, busy, stale. Efeitos duram no intervalo [início, início + duração).

Snapshot contém tick, phase (ready, normal, extra, ended), paused, scores, charges, units por id com robot, team, lane, pos, hp, next_shot, respawn_at e status, effects com owner e expires, motor com pos e carrier anulável, result anulável com winner A/B/null e reason delivery/clock/pickup/draw. Evento inclui match_id, seq, tick, type, actor, target, pos e payload quando aplicável. Registrar Cast, Rejected, Hit, Down, Drop, Respawn, Pickup, Clash, Extra e End. Reproduzir a partida com versão, planos e comandos aceitos e recusados, IA desligada no replay. Comparar eventos sem ID de sessão. Ordenar entidades explicitamente, nunca pela ordem da árvore.

Salvar {"v":1,"unlocked":1,"sound":true,"music":true,"reduced":false,"large":false}. Escrever temporário, reler e validar antes da troca, preservar cópia anterior. Sem save de luta parcial. Em corrupção, recuperar backup ou padrão com aviso. Versão futura fica preservada sem sobrescrita. Perda de foco pausa, retorno exige confirmação. Encerramento do processo volta ao início.

## Execução na raiz do pacote

```sh
godot --version
python3 tools/verificar.py
godot --headless --path game -- --check
godot --path game
```

O terceiro comando testa a navegação S1 com o marcador BH_FLOW_OK. game/tests/flow.gd exercita a cena e game/tests/run.gd testa a simulação. Desde BH-001 criar runner SceneTree que encerra com código 1 em falha e imprime contagens. Comandos previstos após implementação dos respectivos alvos:

```sh
godot --headless --path game --script res://tests/run.gd
mkdir -p build
godot --headless --path game --export-debug Android ../build/BattleHorus-debug.apk
adb install -r build/BattleHorus-debug.apk
adb shell am start -a android.intent.action.MAIN -c android.intent.category.LAUNCHER -p com.horus24.battlehorus
```

Validar o preset Android existente com esse nome, pacote provisório com.horus24.battlehorus, paisagem, ARM64, sem permissões extras. Registrar versão do editor, templates compatíveis, JDK, SDK e aparelho. Conferir documentação oficial do motor instalado antes da exportação. Usar somente assinatura de teste para APK. Em S4 criar preset AndroidRelease para AAB, conferir identificador definitivo, versão, políticas atuais e credenciais externas autorizadas. Executar godot --headless --path game --export-release AndroidRelease ../build/BattleHorus.aab somente com configuração disponível. Não versionar segredos, .godot, builds ou credenciais.

Meta de projeto em aparelho de referência a registrar — 60 fps de apresentação, p95 ≤ 33,3 ms por quadro e simulação a 30 passos/s. Medir dez partidas, tempos e memória por sessão. Investigar crescimento contínuo, pausas e custo de partículas antes de reduzir efeitos. Não alterar regras para melhorar renderização.
