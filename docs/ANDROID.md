# Android · BH-007

O preset Android já está em game/export_presets.cfg. Conferir no editor antes da primeira exportação. Destino de teste ARM64, pacote provisório com.horus24.battlehorus, APK debug assinado com chave local de teste, sem internet. Não distribuir chaves. O preset inclui os JSON de game/data. O diretório referencias fica fora do aplicativo.

## Ambiente validado para exportar a S1

Windows x64, Python 3.12, editor de console e templates Android 4.8.stable, Microsoft OpenJDK 17.0.21.1, SDK Platform 36, Build Tools 36.1.0, Platform Tools e Command-line Tools 24.0 sob cmdline-tools/latest. Exportação direta com ETC2/ASTC habilitado. O editor portátil mantém as configurações, templates e assinatura de teste fora do ZIP. No computador de desenvolvimento, execute na raiz em PowerShell.

```powershell
$env:GODOT = "$env:LOCALAPPDATA\BattleHorusSDK\Godot_v4.8-stable_win64_console.exe"
$env:PYTHONUTF8 = "1"
py -3 tools/work.py check
py -3 tools/work.py apk
```

Em outro computador, configure os dois caminhos do SDK no editor e use sua própria assinatura local de depuração. O APK é um arquivo separado do ZIP de fontes. No celular ARM64 com Android 7.0 ou posterior, transfira o APK, abra pelo gerenciador de arquivos, autorize a instalação dessa origem se solicitado e toque em Instalar. Abra Battle Horus em modo avião e siga QA15. O nível mínimo vem do manifesto e não comprova compatibilidade com um modelo específico.

## Preparação no ambiente de execução

- Identifique a versão com godot --version. Referência testada 4.8 estável. Se o binário não estiver no PATH, defina GODOT com caminho absoluto. No Windows use o executável de console e substitua python3 por py -3.
- Instale os templates correspondentes ao editor pelo gerenciador de modelos de exportação. Confira JDK completo, Android SDK, platform-tools e build-tools compatíveis e caminhos Java SDK Path e Android SDK Path no editor. Consulte a [documentação do Godot](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html) para a versão utilizada. Não grave caminhos locais ou credenciais no projeto.
- Rode a partir da raiz do pacote. O primeiro comando importa as imagens e verifica o guia. O segundo é para o final da S1 quando o jogo e a suíte existirem.

```sh
python3 tools/work.py check
python3 tools/work.py apk
```

O script verifica o arquivo exportado e mostra seu SHA-256. Confirme a assinatura com apksigner verify --verbose build/BattleHorus-debug.apk quando disponível. Valide a instalação separadamente. Listar aparelhos antes de selecionar um destino autorizado.

```sh
adb devices -l
adb install -r build/BattleHorus-debug.apk
adb shell am start -a android.intent.action.MAIN -c android.intent.category.LAUNCHER -p com.horus24.battlehorus
```

Se houver vários destinos, use adb -s SERIAL. Em conflito de assinatura não desinstale automaticamente. Teste em modo avião, com toque real, pausa, retorno e revanche. Registre aparelho, Android, ABI, versão, assinatura verificada, resultado de QA15 e falhas. Uma instalação limpa precisa de perfil de teste livre. A versão candidata e o AAB pertencem à S4.

## Notebook Windows · dispositivo virtual dedicado

Na Área de Trabalho abra **Battle Horus - Android**. O atalho usa pythonw e tools/emulador.pyw copiado no diretório local BattleHorusSDK. Ele inicia BattleHorus33 ou reutiliza a janela aberta, confere a identidade do emulador na porta 5582, instala o APK x86-64 se ausente e chama a atividade do jogo. Aguarde a inicialização do Android. Clique em Lutar e depois nos retratos. A tecla Esc corresponde a Voltar. Feche a janela do dispositivo para liberar memória.

O ambiente local usa Android Emulator 37.3.10, AOSP Android 13 API 33 x86_64 revisão 2, WHPX, dois núcleos virtuais e 2048 MB. A janela usa a GPU do notebook via OpenGL e a opção -feature -Vulkan apenas no emulador. A imagem, os binários, as configurações do AVD e a assinatura ficam fora do ZIP. Os dados persistem entre inicializações. O arquivo de diagnóstico local é %LOCALAPPDATA%\BattleHorusSDK\emulador.log.

O preset AndroidEmulador usa o mesmo código e pacote do celular, com outra ABI. Para atualizar uma instalação neste notebook com o dispositivo virtual já iniciado, mantenha a mesma assinatura e use PowerShell na raiz.

```powershell
$d = "$env:LOCALAPPDATA\BattleHorusSDK"
& "$d\Godot_v4.8-stable_win64_console.exe" --headless --path game --export-debug AndroidEmulador ../build/BattleHorus-x86_64.apk
& "$d\sdk\platform-tools\adb.exe" -s emulator-5582 install -r build/BattleHorus-x86_64.apk
Copy-Item build/BattleHorus-x86_64.apk -Destination $d
```

Use o APK ARM64 no POCO. Os testes no emulador são separados do aceite em aparelho físico.

### Espelhamento USB no notebook

O atalho Espelhar celular - USB inicia o scrcpy 5.2 instalado em %LOCALAPPDATA%\BattleHorusSDK\scrcpy-win64-v5.2. Conecte um único aparelho com depuração USB autorizada. O seletor --select-usb ignora dispositivos virtuais. A opção --no-audio mantém o áudio no celular e --no-clipboard-autosync evita a sincronização automática da área de transferência. Não é preciso instalar outro aplicativo no celular. Para encerrar o espelhamento, feche a janela POCO - Espelhamento USB.
