"""Use python3 tools/work.py check ou python3 tools/work.py apk."""
from pathlib import Path
import os,sys,subprocess,shutil,zipfile,hashlib
root=Path(__file__).resolve().parents[1]
os.chdir(root)
mode=sys.argv[1] if len(sys.argv)>1 else 'check'
if mode not in ('check','apk'):raise SystemExit('Use check ou apk')
engine=os.getenv('GODOT') or shutil.which('godot') or shutil.which('godot4')
def run(args,markers=()):
    print('+', *args,flush=True)
    r=subprocess.run(args,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,errors='replace',timeout=300)
    print(r.stdout)
    if r.returncode or 'ERROR:' in r.stdout or any(m not in r.stdout for m in markers):
        raise SystemExit('Falha em '+str(args))
run([sys.executable,'tools/verificar.py'])
if not engine:raise SystemExit('Defina GODOT com o caminho do executável do editor.')
base=[engine,'--headless','--path','game']
run([engine,'--version'])
run(base+['--import'])
run(base+['--quit-after','4'])
run(base+['--','--check'],['BH_FLOW_OK'])
if mode=='check':sys.exit(0)
if not Path('game/tests/run.gd').is_file():raise SystemExit('Sprint 1 pendente. Implemente o runner e a partida antes de exportar.')
run(base+['--script','res://tests/run.gd'])
out=root/'build'
out.mkdir(exist_ok=True)
apk=out/'BattleHorus-debug.apk'
temp=out/'BattleHorus-em-teste.apk'
if temp.exists():raise SystemExit('Confira o APK temporário da tentativa anterior antes de continuar.')
run(base+['--export-debug','Android',str(temp)])
with zipfile.ZipFile(temp) as z:
    if z.testzip() or 'AndroidManifest.xml' not in z.namelist() or not any(n.startswith('lib/arm64-v8a/') for n in z.namelist()):
        raise SystemExit('Estrutura de APK inválida')
temp.replace(apk)
print(apk,hashlib.sha256(apk.read_bytes()).hexdigest())
