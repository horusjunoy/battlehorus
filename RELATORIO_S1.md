# Battle Horus · Relatório de testes da Sprint 1

## Revisão 0.1.4 (5) · 23/12/2026

**APKs debug locais.** Instalação por atualização e abertura confirmadas no POCO X7 Pro ARM64 e no emulador Android 13 x86_64. Espelhamento USB aberto. Sem publicação. Falta repetir QA15 integral em modo avião no aparelho físico e observar se a explicação é suficiente para Horus.

| Verificação | Resultado observado |
|---|---|
| py -3 tools/work.py apk | BH_ART_OK e BH_FLOW_OK, dez revanches, 33 verificações sem falhas. [Log](evidencias/S1-014.txt) |
| Godot 4.8, testes de escolhas | Mira guiada congela tempo. Cancelar preserva reserva. Cada especial desconta uma carga. Rever mantém o estado. Tempo real permite avanço na mira. |
| Rebite | Esperar alvo liberou Pingo no passo 239. [Prévia](evidencias/previa_cabo.png) e [puxão](evidencias/puxando.png). Na versão 0.1.3 no emulador, [aviso de afastamento](evidencias/Emulador/tela013.png) e [motor com Pingo após puxão](evidencias/Emulador/puxou013.png). |
| Tiro contra Muro rival | Passo 489, [acerto da Rebite](evidencias/impacto489.png) de 8 pontos. Passo 521, [bloqueio](evidencias/impacto521.png) sem dano. Repetir não consumiu tempo nem carga. |
| AndroidEmulador 0.1.4 | [Ver tiro](evidencias/Emulador/disparo014.png) congelou em 00:53 com dano 8. Início do Android e retorno mostraram [pausa com controles](evidencias/Emulador/pausa014.png). O log da versão anterior no POCO indicou alteração indevida da árvore durante a perda de foco. A atualização adia a reconstrução dos botões. No AVD não houve nova falha e houve aviso de recompilação de shader. |
| Godot --headless --path game --script res://tests/tactics.gd | [18 partidas, zero divergências](evidencias/Taticas-014.txt). Sem ação houve derrota. Buscar motor nos passos 1, 30, 60 e 90 venceu. No passo 120 perdeu. Fugir com motor nos nove instantes testados de 300 a 420 venceu. Cada partida teve no máximo um atalho. Outras sequências podem mudar os resultados. |

Arte de queda e transporte gerada com imagegen a partir do material do projeto. [Referências e prompt](referencias/ESTADOS.md). A apresentação interpola os eventos instantâneos e afasta desenhos sobrepostos. O disparo em câmera lenta é ilustrativo. O dano e o bloqueio vêm da simulação. A partida pode terminar antes de haver um tiro em alcance.

apksigner v2 e v3 e zipalign -c -P 16 4 aprovados em ambas as arquiteturas. SHA-256 dos arquivos entregues em separado do ZIP.

- ARM64 `6793cf16369a1585ed125faec3cc15e7d8ed66fb84682e9310bcfedf71408677`
- x86_64 `bccaa61871d30f4f89a088744920b17494c3726c5475ab168bd19fb67dbe516f`

## Revisão 0.1.1 (2) · 23/12/2026

**Aprovada na automação e no emulador.** O POCO saiu da lista do ADB antes da atualização. A versão física testada foi 0.1.0. O aceite da versão 0.1.1 no celular segue pendente.

A formação mostra a saída da base azul, a coleta no centro e a volta. O toque no nome prepara o especial sem gastar. O segundo toque escolhe o alvo e o efeito é informado após execução. Os robôs se movimentam e atiram automaticamente. O resultado identifica os dois times e quem fez a entrega.

- Windows, py -3 tools/work.py apk — BH_FLOW_OK, dez revanches, os três especiais confirmados por cliques e 33 verificações com zero falhas. Ver evidencias/S1-011.txt.
- Android Emulator 37.3.10, Android 13 x86_64, modo avião, Wi-Fi desligado e nenhuma rede padrão. Substituição com adb -s emulator-5582 install -r confirmada pelo versionName. O primeiro comando de atualização não encontrou o emulador durante o reinício do ADB. Repetido após wait-for-device com sucesso.
- Pingo seguido de Avançar na rota resultou em vitória por 1 a 0 com entrega de Muro. Revanche sem especial humano resultou em derrota por 0 a 1 com entrega do Muro rival. Reinício do processo em modo avião retornou à formação. Capturas em evidencias/Emulador no ZIP. A emulação apresentou lentidão, inclusive com a GPU do notebook. A legibilidade foi inspecionada tecnicamente. Falta observar a compreensão por quem joga.
- ARM64 build/BattleHorus-debug.apk, SHA-256 `00e49a404905852cc7d99c15f52b25c262ea9726de8156de52a0a5913b8e0c4f`
- x86_64 build/BattleHorus-x86_64.apk, SHA-256 `31627a32f079696e509a14bd53c5d18f2a4699186b5e62ffdb51eb7284d50bf9`
- apksigner v2 e v3 e zipalign aprovados nas duas arquiteturas. Persiste o aviso de ícone temático descrito no histórico. O projeto agora pede OpenGL Compatibility também no Android. Verificar no POCO depois da atualização.

## Histórico anterior à revisão

23/12/2026 · versão 0.1.0 (1) · pacote com.horus24.battlehorus

**APK debug exportado, instalado e aberto no POCO X7 Pro.** A primeira rodada não encontrou aparelho. Na retomada, o ADB reconheceu um POCO X7 Pro (2412DPC0AG, Android 17, API 37, arm64-v8a). A instalação retornou Success e a abertura a frio retornou Status ok, TotalTime 840 ms. É uma leitura isolada do Android, não uma medição do tempo até a primeira interação. O modo avião permaneceu desligado.

## Arquivo anterior, substituído por 0.1.1

- build/BattleHorus-debug.apk · 37.382.958 bytes · ARM64 · paisagem · API mínima 24 e alvo 36.
- SHA-256 `1858b4c17cb3cc58e7fbe89e095f3821f5bf09ab5b8db5d88f5e3c45c8e704ce`
- Assinatura local de depuração com um signatário, esquemas v2 e v3 verificados. Nenhuma chave acompanha a entrega.
- O manifesto contém MAIN e LAUNCHER, sem pedido de INTERNET. O APK inclui os dois JSON e os scripts compilados. A integridade ZIP passou e zipalign -c -P 16 4 retornou 0.

## Execução observada

Windows x64, Python 3.12.10, Godot e templates 4.8.stable (6b1d9928d), Compatibility, OpenJDK 17.0.21.1, Platform 36, Build Tools 36.1.0, Platform Tools 37.0.3 e Command-line Tools 24.0. O teste com renderização usou OpenGL 3.3 em GeForce GTX 1050. Os passos acelerados medem regras, sem indicar desempenho em tempo real.

| Entrega | Critério e resultado |
|---|---|
| BH-001 · QA01–02 | PASSOU. Seis vivos, motor neutro, uma carga por lado e duas simulações iguais após 78 unidades em 30 passos. |
| BH-002 · QA03–05 | PASSOU. Dupla queda no passo 1, retorno no 91, recuo de 48, desempate por vaga, transporte de 54,6 unidades em 30 passos e um único encerramento. |
| BH-003 · QA06–07 | PASSOU. Entrega precedeu posse no passo 1800. Queda sem coleta abriu prorrogação. Coleta em 1801 ou 2100 venceu. Disputa ou ausência de coleta ao final empatou. Estado final imutável. |
| BH-004 · QA08–10 | PASSOU. Reserva limitada, rejeições sem custo, ordem dos comandos, projeção, cruzamento do motor, combinação impulso e guincho, esquina bloqueada, limite carregado e escudo frontal por 75 passos. |
| BH-005 · QA11–12 | PASSOU. Troca de posse mudou funções. A IA puxou com economia de 60. Miras distintas não afetaram a decisão. Replay com comandos aceitos e rejeitados reproduziu eventos, estado e vencedor. |
| BH-006 · QA13–14 | PASSOU na automação do Godot. Cancelamento, pausa de 5 segundos, perda de foco simulada, descarte de comando, reinício e derrota por tempo com Rebite rival em cenário preparado. Dez revanches sem duplicação do sinal testado. Revisão das capturas no computador. Interação manual no aparelho pendente. |
| BH-007 · QA15 | Exportação e verificação PASSARAM. Instalação e abertura PASSARAM na retomada. QA15 parcial, ainda falta completar a sequência em modo avião. |

O runner registrou **33 verificações e zero falhas**. O teste de navegação separado emitiu BH_ART_OK e BH_FLOW_OK. Nas dez revanches, cinco impulsos de 150 unidades após 45 passos resultaram em cinco entregas azuis no passo 592. Nas outras cinco partidas sem especial humano, o rival entregou no passo 815. São duas sequências determinísticas repetidas. A amostra não estima equilíbrio entre jogadores.

## Reproduzir

Execute na raiz com o ambiente de docs/ANDROID.md. O comando apk também executa as verificações anteriores.

```text
py -3 tools/verificar.py
py -3 tools/work.py check
godot --headless --path game --script res://tests/run.gd
godot --path game --resolution 1280x720 -- --check --capture
py -3 tools/work.py apk
apksigner verify --verbose build/BattleHorus-debug.apk
zipalign -c -P 16 4 build/BattleHorus-debug.apk
aapt2 dump badging build/BattleHorus-debug.apk
adb devices -l
```

A saída resumida e as capturas de formação, impulso, guincho, combate e resultado ficam em evidencias/ no ZIP. As cenas preparadas ficam em game/tests. O jogo normal não tem botão para forçar um resultado.

## Falhas corrigidas e riscos

A primeira verificação encontrou o editor ausente. Após preparar o editor, a exportação exigiu Build Tools 36.1.0, Command-line Tools, compressão ETC2/ASTC e ícone configurado. As tentativas incompletas foram descartadas como entregas. A compilação final passou no script do projeto com box.png como ícone. O utilitário antigo aapt falhou ao ler um atributo no pacote intermediário. A inspeção final usou aapt2.

O AAPT2 avisa que o recurso opcional themed_icon.xml não existe. O manifesto aponta para mipmap/icon (0x7f0a0000), com icon.xml e os arquivos WebP presentes. Conferir o ícone em lançadores com tema. As capturas de 2712 × 1220 mostram o jogo em paisagem com margens laterais. ADB enviou toques e foram observados formação, mira, pausa, combate e derrota por entrega do Muro rival. Isso não substitui uma avaliação de toque manual, recortes ou fluidez. As evidências do aparelho estão em evidencias/POCO no ZIP.

## Instalação e aceite restante

Em um Android ARM64 compatível, abra o APK transferido pelo gerenciador de arquivos e autorize a instalação dessa origem se solicitado. Em caso de assinatura incompatível, preserve a instalação anterior. Para QA15, registre modelo, Android e ABI, ative modo avião, instale, abra e toque em Lutar. Use o impulso de Pingo para a direita logo no início, teste Pausa e Continuar, vença, peça Revanche, encerre e reabra sem rede. Registre a execução antes de fechar BH-007. Não houve publicação.
