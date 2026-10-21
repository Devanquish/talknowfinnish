from pathlib import Path
import json,hashlib,shutil
root=Path('outputs/EuroTalk Source Recovery');w=root/'Windows';m=root/'Mac'
idx=json.loads((w/'index.json').read_text());classes={c['name'].lower():c for c in json.loads((w/'classes.json').read_text())};forms=json.loads((w/'form-events.json').read_text());resolved=[];unresolved=[]
for form in forms:
 for ev in form['events']:
  c=classes.get(form['className'].lower());seen=set();match=None
  while c and c['name'] not in seen:
   seen.add(c['name']);match=next((x for x in c['methods'] if x['name'].lower()==str(ev['handler']).lower()),None)
   if match:break
   c=classes.get((c['parent'] or '').lower())
  item=dict(form=form['name'],**ev)
  if match:item['address']=match['address'];resolved.append(item)
  else:unresolved.append(item)
(w/'event-resolution.json').write_text(json.dumps(dict(resolved=resolved,unresolved=unresolved),ensure_ascii=False,indent=2))
mi=json.loads((m/'index.json').read_text());b=(m/'main.sc45').read_bytes()
for r in mi['scripts']:
 raw=(m/'raw'/Path(r['file']).with_suffix('.bin')).read_bytes();assert raw==b[r['offset']:r['offset']+r['length']];assert hashlib.sha256(raw).hexdigest()==r['sha256']
rows=(w/'pseudocode/decompilation.tsv').read_text().splitlines()[1:];assert len(rows)==843 and all(x.endswith('\tOK') for x in rows)
allrows=(w/'pseudocode/all-functions.tsv').read_text().splitlines()[1:];assert len(allrows)==6638 and all(x.endswith('\tOK') for x in allrows)
assert len(list((w/'forms').glob('*.json')))==74 and not idx['errors']
report=dict(mac_unique_scripts=mi['unique_scripts'],mac_verified_records=mi['records'],mac_source_lines=sum(len(f.read_text().splitlines()) for f in (m/'scripts').glob('*')),windows_forms=74,windows_objects=sum(f['objects'] for f in forms),windows_event_bindings=sum(len(f['events']) for f in forms),resolved_event_bindings=len(resolved),unresolved_event_bindings=unresolved,named_methods_decompiled=len(rows),all_functions_decompiled=len(allrows),limits=['Successful export does not establish semantic correctness of decompilation.','SC45 text-record extraction does not establish completeness or active-object ownership.','No native application or DMG has been completed.'])
(root/'verification.json').write_text(json.dumps(report,ensure_ascii=False,indent=2));print(json.dumps(report,ensure_ascii=False,indent=2)[:3500])
