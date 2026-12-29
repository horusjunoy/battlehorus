# Battle Horus • Adendo visual 1.1 • 23/12/2026

Complementa o pacote Codex 1.0. S0 ganhou uma referência visual navegável. S1 e os testes de produto continuam pendentes. Não substituir o projeto Godot pelo HTML. Próximo passo BH-001 e, em BH-006, usar estas imagens como referência de apresentação.

## Para abrir

Abra referencias/index.html no navegador mantendo a estrutura do pacote. Em paisagem, toque em Jogar, escolha três robôs, confira as rotas e toque em Lutar. Os retratos revelam custo e descrição. Ver desfechos percorre exemplos de resultado. O relógio é ilustrativo. A campanha mostra a introdução e a engrenagem explica o escopo da prévia.

## Para o Codex

- T02 • ../game/arte/home.png, 1672 × 941, conceito de abertura. Botões e logo estão na ilustração. Para produção separar fundo, marca e controles nativos acessíveis.
- T03–T07 • ../game/arte/ref.png, 1536 × 1024 RGBA. Pingo, Muro, Rebite, Faísca, Fita e Broca. Usar AtlasTexture no Godot com as regiões aproximadas [x,y,largura,altura] de ../game/data/regioes.json. Margens diferentes por silhueta. Revisar bordas e pivôs antes de animar. Um desenho estático por personagem.
- T04–T05 • ../game/arte/arena.png, 1672 × 941. Cais sem interface. Centros das rotas em 30% e 70% da altura. Bases em 9% e 91% da largura. Ponte em 50%. Mapear coordenadas de simulação da documentação para esses pontos, inverter transformação no toque. Não usar pixels para colisão. A abertura e a arena usam enquadramentos diferentes.
- A07 • ../game/arte/box.png, 1254 × 1254 RGBA. Motor de vento, silhueta dourada. Manter separado do fundo para posse e queda.
- Todos os PNG foram gerados para este projeto com IA. Preservar os originais e registrar direitos e revisão antes da distribuição. Pingo ganha destaque como hipótese de mascote. Contraste de times indicado por círculo ciano e quadrado laranja.

Verificação de lógica em Node com DOM simulado, incluindo escolha inválida, troca, formação, habilidade, pausa e três desfechos. Renderização no navegador e toque físico pendentes. Ainda faltam animações, integração com simulação, telas finais de opções e campanha, Farol, Íris, Zero e som.
