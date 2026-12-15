"""Build the offline Finnish/Russian review from local disc assets (requires Pillow)."""
from pathlib import Path
import json,base64,hashlib
from PIL import Image
from io import BytesIO
root = Path(__file__).resolve().parents[1]
out = root.parent / 'VocabularyReview'
out.mkdir(exist_ok=True)
d=json.load(open(root / 'Resources/practice.json'))
d['Food']={'items':json.load(open(root / 'Resources/food.json')),'order':list(range(1,42))}
pr=json.load(open(root / 'Resources/print.json'))
notes={
('Food',37):'На диске напечатано «пица». Правильное написание — «пицца». В метаданных аудиозаписи исправлено.',
('Food',36):'Точнее — «картофель фри». Именно он на картинке.',
('Phrases',15):'Tupakointi kielletty означает «Курение запрещено». Русская подпись на диске выражает просьбу о месте для некурящих.',
('Phrases',17):'Junalippu — билет на поезд. В русском варианте вид транспорта не указан.',
('Phrases',21):'Точнее — «Здесь безопасно плавать?». В финском вопросе речь именно о безопасности.',
('Phrases',28):'Финский тост Kippis! обычно передают как «За здоровье!» или «Будем!».',
('Shopping',31):'Hiusharja — щётка для волос. На следующей карточке kampa — гребень.',
('Body',5):'Sääri — голень, часть ноги между коленом и стопой.',
('Words',39):'Hiekkaranta — песчаный пляж.'}
s=['''<!doctype html><html lang="ru"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Финский · Сверка карточек</title>
<style>body{max-width:860px;margin:auto;padding:20px;font:16px/1.5 system-ui;color:#222643;background:#f6f7fc}h1{line-height:1.15}nav{position:sticky;top:0;background:#f6f7fc;padding:10px 0;border-bottom:1px solid #ccc}select,button{padding:9px;font:inherit;border:1px solid #adb0c5;border-radius:8px;background:white}article{display:grid;grid-template-columns:40px 90px 1fr 1fr;align-items:center;background:white;margin:3px 0;padding:8px;border-radius:8px}img{max-width:100%;margin:auto}aside{grid-column:2/-1;color:#6b400b;background:#fff2d6;padding:8px;margin:6px;border-radius:5px}small{color:#665c78}@media(max-width:600px){article{grid-template-columns:30px 60px 1fr}img:nth-of-type(3){grid-column:3}img:first-of-type,small{grid-row:span 2}}</style>
<h1>Финский язык · 275 карточек</h1><p>Слева — финская подпись, справа — русская. На узком экране русский перевод расположен ниже. Номера соответствуют диску. Для времени и частей тела использованы иллюстрации печатного словаря. Пояснения добавлены отдельно от исходных карточек.</p>
<nav><select aria-label="Тема" onchange="refresh()"><option value="">Все темы</option>''']
topics=dict(zip('Words Food Colours Phrases Body Numbers Time Shopping Countries'.split(),['Первые слова','Еда','Цвета','Фразы','Части тела','Числа','Время','Покупки','Страны']))
for k,v in topics.items():s.append(f'<option value="{k}">{v}</option>')
s.append('</select> <label><input type="checkbox" onchange="refresh()"> Только с пояснениями</label> <span id="count"></span></nav>')
def img(a,alt):
 f=root / 'Resources/assets'/a['file']
 raw=root.parent / 'EuroTalk Data/Disc/data'/a['source']
 assert hashlib.sha256(raw.read_bytes()).hexdigest()==a['sourceSHA256'],raw
 im=Image.open(f).convert('RGBA');im.thumbnail((300,160))
 b=BytesIO();im.save(b,format='PNG')
 return f'<img alt="{alt}" loading="lazy" src="data:image/png;base64,'+base64.b64encode(b.getvalue()).decode()+'">'
for k,v in topics.items():
 s.append(f'<section id="{k}"><h2>{v}</h2>')
 for i,n in enumerate(d[k]['order']):
  t=d[k]['items'][str(n)]
  pic=t.get('picture') or pr[k]['items'][i]['picture']
  s.append(f'<article><small>{n}</small>'+img(pic,'Иллюстрация')+img(t['target'],'Финский')+img(t['source'],'Русский'))
  if (k,n) in notes:s.append('<aside>'+notes[k,n]+'</aside>')
  s.append('</article>')
 s.append('</section>')
s.append('''<script>function refresh(){let n=0;for(let s of document.querySelectorAll('section')){let m=0;for(let a of s.querySelectorAll('article')){const show=(!document.querySelector('select').value||s.id===document.querySelector('select').value)&&(!document.querySelector('input').checked||a.querySelector('aside'));a.style.display=show?'grid':'none';if(show)m++}s.hidden=!m;n+=m}document.getElementById('count').textContent=' · '+n}refresh()</script></html>''')
assert ''.join(s).count('<article>')==275
(out/'Finnish-Russian.html').write_text(''.join(s))
