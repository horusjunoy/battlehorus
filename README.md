# Battle Horus · Sprint 1 · 0.1.4

Partida offline no Cais de Orla. O APK de teste ARM64 é entregue à parte. Veja [instalação e compilação](docs/ANDROID.md), [relatório da sprint](RELATORIO_S1.md) e [estado](ESTADO_DO_PROJETO.md).

## Experimente primeiro

Toque em **Lutar** e depois em **Buscar motor** na largada. Veja o resultado e toque em **Continuar**. Para entender um tiro, toque em **Ver tiro** e espere o disparo. **Rever tiro** repete a cena. Quando o rival estiver com o motor, tocar nele também acompanha o ataque. A vida precisa chegar a zero para ele soltar a caixa. Os dois times podem pegá-la.

## Primeira partida

1. Confira as rotas e toque em **Lutar**. Seu time é o dos círculos azuis. Pegue o motor no centro e volte à base azul à esquerda. Se ninguém entregar em 60 segundos, vence quem tiver a posse. Com o motor livre, a primeira coleta nos 10 segundos extras decide.
2. Os robôs saem da sua base, buscam o motor no centro e voltam sozinhos. No modo **Passo a passo**, toque no robô azul ou no botão dele. A partida pausa. Experimente **Pingo** e depois **Pingo → Motor** no início ou use o atalho **Buscar motor** com um toque. Confira o resultado, toque em **Rever ação** quantas vezes quiser e depois em **Continuar**. A faixa amarela também permite escolher um ponto específico.
3. Escolha **Muro → seta direita** para bloquear tiros vindos da direita. Use **Rebite → Puxar Pingo** quando estiverem na mesma reta e próximos. Se ninguém estiver ao alcance, **Esperar alvo** retoma a luta e pausa assim que houver uma opção. O aliado vai até Rebite, levando o motor se estiver com ele. Cada ação custa uma carga. A reserva recupera uma a cada oito segundos e comporta duas.
4. O botão **Passo a passo** na formação alterna para **Tempo real**. **Voltar** cancela a mira ou pausa. **Revanche** mostra as mesmas equipes antes de outra luta.

![Combate no Cais](evidencias/combate.png)

## Jogar no notebook de desenvolvimento

Use **Battle Horus - Android** na Área de Trabalho para abrir o dispositivo virtual sem celular. Para controlar o aparelho conectado com o mouse, use **Espelhar celular - USB**. O scrcpy 5.2 foi instalado localmente, com seleção USB, sem gravação, sem redirecionar áudio e sem sincronização automática da área de transferência. O espelhamento mostra a tela inteira do celular. Feche a janela para encerrar. As ferramentas instaladas e os atalhos são locais ao notebook e não acompanham o ZIP. [Detalhes do emulador](docs/ANDROID.md).

## Desenvolvimento

Extraia todo o ZIP. Use o editor Godot 4.8 estável e Python 3. Execute `python3 tools/work.py check` antes de abrir game/project.godot. No Windows use `py -3`. F5 inicia a formação. A compilação com `python3 tools/work.py apk` exige os componentes descritos em docs/ANDROID.md.

[Orientações originais](INICIAR_NO_WORK.md) · [Regras](docs/GAME_DESIGN.md) · [Dados](game/data/regras.json) · [Arquitetura](docs/ARQUITETURA.md) · [Testes](docs/TESTES.md) · [Fila](docs/BACKLOG.md)

A prévia HTML e home.png são referências históricas. A seleção de seis robôs fica para S2. Campanha e áudio ficam para S3.
