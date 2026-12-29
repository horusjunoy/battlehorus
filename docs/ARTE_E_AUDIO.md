## Atualização integrada 1.2

As artes estáticas provisórias em game/arte estão disponíveis para uso imediato. Veja referencias/ARTE.md para dimensões e procedência. A tabela abaixo define as metas finais de produção. A cena atual usa o atlas, a caixa e a arena.

# Oficina sobre as nuvens

Pistas de aço azul sobre nuvens em camadas, remendos, rebites grandes e faixas de carga. Reservar amarelo #FFDA69 para motor e destino. Fundo #0D2034, pista #284460, texto #FFF6DD, círculo próprio #61E1EB e quadrado rival #FF946A. Nome e pictograma em tinta escura nas superfícies claras. Carga em losangos preenchidos. Portador com aro duplo, energia em barra segmentada. Verificar contraste de texto normal ≥4,5:1 como meta interna.

|ID|Desenho e proporção|Entrega planejada|
|---|---|---|
|A01–06|Pingo gota 2:3 e roda. Muro bloco 5:4 e esteiras. Rebite triângulo 1:1 e gancho. Faísca cruz 3:2. Fita bobina 1:1 com papel. Broca cunha 3:2.|Por robô, PNG RGBA 128² por quadro, pivô central, frente para direita. Retrato 256².|
|A07|Caixa com hélice e setas, 1:1|96², quatro quadros a 8 fps.|
|A08–09|Cais com cabos soltos e Farol com sombra dupla|Fundo 1920 × 1080 e grafo vetorial separado, sem texto incorporado.|
|A10|Escudo em arco, impulso com rastro, cabo, anel pulsante, duplicata pontilhada, ponte listrada|Seis efeitos 256², máscara ajustada ao alcance real.|
|A11|Íris e Zero em rádio, ícones de toque, pausa, relógio e carga|Retratos 512², ícones SVG com grade 48.|
|S01–06|Roda acelerando, porta metálica, mola, zumbido, papel, perfuração|Seis WAV mono 48 kHz 16 bits, 0,15–0,6 s.|
|S07–12|Coleta com voz da caixa, queda, aviso, entrega, toque, retorno|WAV mono mesma taxa, até 1,5 s. Legendar a voz.|
|S13|Tema de oficina com percussão de ferramentas|OGG estéreo em laço de 48 s, sem voz.|

Inventário previsto, sem arquivos finais licenciados. Criar internamente e registrar em assets/creditos.csv os campos id, arquivo, autor, origem, licença, prova, data. Validar titularidade antes de distribuir. Wireframe usa primitivas e fonte padrão do motor. Manter fontes de produção separadas das exportações.

Repouso 4 quadros a 6 fps, andar 8 a 12 fps, tiro 3 a 15 fps, queda 5 a 15 fps. A animação segue a simulação. Deixar o primeiro quadro de impacto no evento e evitar tremor global. Reduzir efeitos remove partículas, balanço e flashes, preserva avisos, barra e trajetória. Prioridade sonora voz > objetivo > habilidade > tiro. Máximo de quatro tiros audíveis por segundo, abaixar música durante voz, silenciar na pausa. Testar identificação em cinza com nomes ocultos, depois com som desligado.
