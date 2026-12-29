# Battle Horus • Implementação do primeiro APK jogável

Extraia este ZIP em uma pasta de trabalho gravável. A raiz correta contém AGENTS.md e game/project.godot. Não é necessário obter outros pacotes do projeto. Se houver outro repositório no destino, inventarie e compare antes de integrar. Não sobrescreva trabalho local.

## Instrução de execução para o Codex

Implemente a Sprint 1 completa, BH-001 a BH-007, neste projeto Godot. Leia AGENTS.md, ESTADO_DO_PROJETO.md, docs/BACKLOG.md e cada ficha. Execute o trabalho até o APK de teste, sem parar no planejamento. Preserve as artes e transforme a cena de demonstração em jogo offline. A seleção de seis personagens do HTML antecipa a S2. Comece com Pingo, Muro e Rebite fixos, adversário visível, duas rotas, um motor, combate automático, especiais acionados pelo jogador, pausa, resultado e revanche. Remova o atalho de resultado. Faça a IA jogar pelas mesmas regras. Não use o HTML como jogo ou WebView.

1. Execute python3 tools/work.py check para importar as texturas e verificar o ponto de partida. Confira cedo as dependências em docs/ANDROID.md. Resolva dependências disponíveis no ambiente autorizado. Se faltar SDK, continue a implementação e os testes independentes.
2. Trabalhe na ordem do backlog. Escreva o runner em BH-001. Execute os casos QA01–QA14 e registre evidências. Mantenha o teste --check cobrindo navegação real com marcador BH_FLOW_OK. Não simule sucesso com saída fixa.
3. Em BH-007 execute python3 tools/work.py apk. Corrija erros do projeto, reteste e ofereça build/BattleHorus-debug.apk como arquivo para download. Com aparelho autorizado e disponível, execute QA15. Sem aparelho, diferencie exportação de instalação.
4. Entregue também o projeto atualizado em ZIP, relatório de testes e instruções para instalar. Não inclua chaves, tokens, cache do motor ou dados pessoais. Não publique. Se não puder exportar, entregue o código atualizado com o erro preciso, dependência ausente e comando de retomada. Não apresente a prévia como APK jogável.
