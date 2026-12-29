from pathlib import Path
import re,json
root=Path(__file__).resolve().parents[1]
def read(p):return (root/p).read_text(encoding='utf8')
def check(ok,label):
    if not ok:raise SystemExit('Falha em '+label)
for p in root.rglob('*.md'):
    for link in re.findall(r'\]\(([^)]+)\)',p.read_text(encoding='utf8')):
        if '://' not in link:check((p.parent/link.split('#')[0]).exists(),link)
back=read('docs/BACKLOG.md')
qa=read('docs/TESTES.md')
cases=re.findall(r'^\|(QA\d+)\|(BH-\d+)\|',qa,re.M)
check(len(set(q for q,t in cases))==len(cases)>=27,'casos')
tasks=sorted((root/'tarefas').glob('BH-*.md'))
check(len(tasks)>=13 and set(p.stem for p in tasks)==set(t for q,t in cases),'tarefas')
for p in tasks:
    t=p.stem
    row=next(line for line in back.splitlines() if f'[{t} ' in line)
    body=read(p)
    for q,owner in cases:
        if t==owner:check(q in row and q in body,q)
    for ref in re.findall(r'\b[RT]\d\d\b',row):
        check(ref in body and ref in read('docs/'+('TELAS' if ref[0]=='T' else 'GAME_DESIGN')+'.md'),ref)
d=json.loads(read('game/data/regras.json'))
check(len(d['robots'])==6 and len(set(d['start']))==3 and set(d['start'])<=d['robots'].keys(),'elenco')
check([d[k] for k in ['normal','extra','respawn']]==[d['hz']*s for s in [60,10,3]],'tempo')
check(d['charge']['period']==8*d['hz'],'recarga')
for m in d['maps'].values():
    check(m['links']==sorted(set(m['links'])) and d['motor'][0] in m['links'] and set(d['bases'])<=set(m['links']),'mapa')
rows=re.findall(r'^\|[^|]+\|(\d+)\|(\d+)\|(\d+)\|(\d+)\|(\d+)\|',read('docs/GAME_DESIGN.md'),re.M)
check(len(rows)==6,'atributos')
for values,robot in zip(rows,d['robots'].values()):
    check(list(map(int,values))==[robot[k] for k in ['hp','speed','damage','range','period']],'tabela')
print('OK',len(tasks),'tarefas,',len(cases),'casos, links, atributos, tempos e mapas')
