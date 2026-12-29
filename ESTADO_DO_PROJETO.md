# 0.1.4 (5) · check-out de BH-006 e BH-007 · 23/12/2026

Horus pediu para ver queda, puxão, tiro e recuperação. Em 0.1.2 entraram as poses de game/arte/estados.png, a posse, a rota e os atalhos. Em 0.1.3 entrou Passo a passo como padrão com opção Tempo real. Em 0.1.4 a revisão inclui Hit e Block. Sem mudança nas regras, no dano ou na IA. Arquivos principais em game/main.gd, game/view/cais.gd, game/export_presets.cfg, game/tests/flow.gd e game/tests/tactics.gd. Atualizados README, telas, arquitetura, design, backlog, testes e relatório.

py -3 tools/work.py apk, export-debug AndroidEmulador e Godot --script res://tests/tactics.gd passaram. Esperados acerto e bloqueio distintos, pausa funcional, dez revanches e zero divergências. Observados BH_FLOW_OK, 33 verificações aprovadas, 18 cenários conforme esperado e retomada na pausa sem erro de controles no emulador. APKs verificados e instalados no POCO e no AVD. Evidências no relatório. Próximo passo de BH-007 é QA15 físico em modo avião e aceite de compreensão com Horus. Depois BH-008. Sem publicação.

# 0.1.1 · Clareza de T04, T05 e T07

Pedido de Horus em 23/12/2026. Em game/main.gd e view/cais.gd, formação com ida e volta, posse e objetivo dinâmicos, primeiro toque seleciona, segundo confirma, mensagem de ação e gasto pelo evento Cast. Resultado identifica jogador, rival, placar e causa. Sem mudança em sim/, ai/ ou balanceamento. game/tests/flow.gd estende QA13 e QA14. game/project.godot explicita Compatibility no Android para o emulador e game/export_presets.cfg mantém duas ABIs separadas. tools/emulador.pyw inicia o AVD dedicado.

py -3 tools/work.py apk passou com 33 verificações e BH_FLOW_OK. Preset AndroidEmulador exportado e instalado via adb -s emulator-5582 install -r. Ambos os APKs 0.1.1 passaram em apksigner e zipalign. Evidências em RELATORIO_S1.md e evidencias/S1-011.txt. O POCO não estava mais no ADB para atualizar. Próxima ação de BH-007 é verificar 0.1.1 e QA15 físico, incluindo clareza com Horus. Depois do aceite, BH-008.

# Retomada QA15 · POCO X7 Pro

23/12/2026 · Android 17 API 37, ARM64. Regressões BH_FLOW_OK e 33 verificações sem falhas. APK original confirmado por SHA-256 e assinatura. adb install -r retornou Success, am start -W retornou ok. Formação, pausa, combate, derrota e retorno observados. Capturas em evidencias/POCO. O aparelho estava conectado à rede. QA15 segue parcial até instalação, vitória e reinício em modo avião. Atualizados relatório, backlog e testes.

# Check-out S1 · 23/12/2026

BH-001 a BH-006 implementadas e verificadas em Windows. BH-007 exportada, aceite Android aberto. O check-in está no fim do histórico. Fonte atual em game/. Evidências em [relatório](RELATORIO_S1.md), evidencias/S1.txt e cinco capturas. APK debug ARM64 separado do ZIP.

- BH-001 a 003 · game/sim/config.gd, graph.gd, match.gd, outcome.gd, data/regras.json, project.godot e tests/run.gd. Estado isolado, grafo, combate, posse, relógio e resultado.
- BH-004 e 005 · sim/skills.gd, ai/rival.gd e navegação em match.gd. Comandos, reserva, IA e replay.
- BH-006 · main.tscn, main.gd, view/cais.gd, input/field.gd e tests/flow.gd. Arte original preservada. Formação direta, três habilidades, pausa, derrota, vitória, empate e revanche.
- BH-007 · export_presets.cfg, project.godot, README, docs/ANDROID.md, ARQUITETURA.md, TELAS.md, BACKLOG.md e TESTES.md. Editor e SDK preparados fora do projeto. Sem publicação.
- Esperado em py -3 tools/work.py apk e observado após correções — BH_FLOW_OK, suíte sem falhas (33 verificações), arquivo build/BattleHorus-debug.apk íntegro. Assinatura v2/v3 e alinhamento confirmados. adb devices -l sem destinos. QA15 bloqueado. Conferir ícone temático e controles em aparelho.
- Próxima ação — validar BH-007 em aparelho autorizado em modo avião. Após aceite, BH-008. Não há medição Android ou avaliação humana de equilíbrio.

## Histórico S0

## Entrega integrada 1.2 • 23/12/2026

Único ponto de entrada para o Work em INICIAR_NO_WORK.md. S0 inclui artes estáticas, cena Godot com o trio, guia HTML em referencias/, preset Android preliminar e automação em tools/work.py. A evidência atual está em evidencias/INTEGRACAO.txt. O registro S0 original abaixo é histórico. O projeto ainda requer a Sprint 1. Não há APK neste pacote.

# Battle Horus · 23/12/2026 · documentação 1.0

**S0 documental concluída. S1 pronta para começar.** Horus é o responsável pelo produto. Não foi localizado código anterior do jogo no diretório ou repositório correspondente na busca por nome. A pasta game contém apenas a referência criada nesta etapa.

Confirmado por Horus — nome, Android primeiro, combate 2D acessível e personagens com papéis distintos. Direção adotada para prototipar — Orla, duas rotas, seis robôs e recuperação do motor. Hipóteses ajustáveis — valores, geometria, IA, progressão, narrativa detalhada, identidade e tecnologia. Escolha técnica inicial Godot 4.8 com GDScript, conforme ADR 01.

Documentos vigentes em docs/ — GAME_DESIGN.md, HISTORIA.md, TELAS.md, ARTE_E_AUDIO.md, ARQUITETURA.md, BACKLOG.md e TESTES.md. README.md orienta a entrega. AGENTS.md orienta o ciclo de trabalho. As fichas tarefas/BH-001.md a BH-013.md estão pendentes.

## Evidência e limites

- Ambiente Linux, Godot 4.8.stable.official.6b1d9928d. Fluxo S0 automatizado sem janela com marcador BH_FLOW_OK. Referência e registros em evidencias/S0.txt. Sem validação visual em aparelho.
- Verificação documental cobre referências, dados e vínculos entre tarefas e casos. Os 27 cenários de produto dependem da implementação.
- Sem simulação, IA jogável, arte final, APK ou AAB. Não foram encontrados adb no PATH nem templates no diretório padrão. Verificar ambiente Android no destino.
- Aprendizado de projeto — o guincho exige alinhamento. Mostrar destino antes de confirmar e testar o caso da esquina em QA09. Não há observações de jogadores ainda.

Próxima ação — BH-001. Construir e testar o núcleo de simulação separado da cena. Primeiro marco de produto ao concluir BH-006, uma partida completa. BH-007 trata da instalação de teste.

## Check-in S1
BH-001 ativa, sequência BH-002 a BH-007. ZIP 1.2 extraído à parte e conferido byte a byte, sem divergências ou Git. S0 presente. Windows, Python 3.12.10. py -3 tools/work.py check validou documentos mas bloqueou por falta de editor. Preparando Godot 4.8, templates, JDK e SDK fora do projeto. Aparelho a verificar.

## Check-in BH-007 · retomada QA15
POCO X7 Pro 2412DPC0AG, Android 17 ARM64, ADB autorizado. SHA-256 do APK confere. Pacote ausente no perfil consultado. Início com tela bloqueada e modo avião desligado. Revalidar suíte e instalação offline.

## Check-in · Emulador no notebook
Pedido de Horus após instalação no POCO. Windows 11 Home, i7-7700HQ, hipervisor detectado. Instalar o Android Emulator e imagem Android 13 x86_64 fora do projeto. Preservar o APK ARM64 e criar preset separado.

## Check-out emulador e espelho · check-in clareza
Atalhos instalados para AVD e scrcpy USB. Exportação AndroidEmulador, apksigner e zipalign passaram. Android 13 x86_64 em modo avião sem rede padrão, partida com vitória de Rebite e reabertura confirmadas. Inicialização antecipada durante extração falhou. SwiftShader lento, corrigido com GPU host e OpenGL. Janela de espelhamento USB abriu com o POCO junto ao emulador. QA15 físico segue parcial.
BH-006/007 reabertas por Horus. A instrução mandava ir à esquerda antes da coleta, retratos ocultavam a função e a confirmação não tinha retorno persistente. Ajustar somente compreensão, repetir suíte e testar a nova interface no AVD.

## Check-in · orientação durante a disputa
Horus quer identificar a posse e impedir a entrega, além de aprender a vencer. BH-006/007. Base 0.1.1, derrota sem intervenção no passo 815. Avaliar janelas de ação e orientar com o estado real, sem mudar a regra de vitória.
