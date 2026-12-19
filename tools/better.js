<script>
/* Better tracker: in a Hebrews lesson, every one of the 13 "better" verses in the tracker can be tapped to read it (KJV or BSB, following the switch), with its note once the series has reached it and the lesson it comes in if not; tap it again to go back to this week's note. Verses come from ../../bible/<version>/heb.json. Add each new note here when a lesson reaches its "better", then paste this file into every Hebrews lesson. */
{
const box=document.querySelector('#better .bt'),list=box&&box.querySelector('.dots'),pills=list?[...list.children]:[];
if(pills.length===13){
  /* reference, lesson, lesson day, title, the word to mark in the KJV and in the BSB [word, which one], note once reached */
  const B=[
   ['1:4',1,'Tuesday, December 15','Better than the angels',['better',1],['superior',1],'The first “better” in the letter: the Son outranks every angel, because the name he inherited is Son (1:5). The word is <i>kreittōn</i> (G2909), “better” or “greater”; the ESV has “superior.”'],
   ['6:9',6,'Sunday, January 17','Better things that belong to salvation',['better',1],['better',1],''],
   ['7:7',7,'Sunday, January 24','The lesser is blessed by the greater',['better',1],['greater',1],''],
   ['7:19',7,'Sunday, January 24','A better hope',['better',1],['better',1],''],
   ['7:22',7,'Sunday, January 24','The guarantee of a better covenant',['better',1],['better',1],''],
   ['8:6',8,'Sunday, January 31','The mediator of a better covenant',['better',1],['better',1],''],
   ['8:6',8,'Sunday, January 31','Better promises',['better',2],['better',2],''],
   ['9:23',9,'Sunday, February 7','Better sacrifices',['better',1],['better',1],''],
   ['10:34',10,'Sunday, February 14','A better possession',['better',1],['better',1],''],
   ['11:16',11,'Sunday, February 21','A better country',['better',1],['better',1],''],
   ['11:35',11,'Sunday, February 21','A better resurrection',['better',1],['better',1],''],
   ['11:40',11,'Sunday, February 21','Something better',['better',1],['better',1],''],
   ['12:24',12,'Sunday, February 28','A better word than Abel’s blood',['better',1],['better',1],'']];
  const st=document.createElement('style');
  st.textContent='#better .dots li{cursor:pointer;height:36px;-webkit-tap-highlight-color:transparent;transition:box-shadow .15s}'
   +'#better .dots li[aria-pressed=true]{box-shadow:0 0 0 2px var(--card),0 0 0 4px var(--acc)}#better .dots li:focus{outline:none}#better .dots li:focus-visible{box-shadow:0 0 0 2px var(--card),0 0 0 4px var(--acc)}'
   +'#better .bt-h{font-size:14px;color:var(--soft);font-style:italic;margin:-4px 0 14px}#better .bt-k{font-size:14px;color:var(--soft);margin:0 0 4px}'
   +'#better .bt-v{margin:12px 0;padding:10px 14px;border-left:3px solid var(--acc);border-radius:0 14px 14px 0;background:color-mix(in srgb,var(--acc) 8%,transparent);font-style:italic;line-height:1.55}'
   +'#better .bt-v mark{background:none;color:var(--acc);font-style:normal;font-weight:600}#better .bt-v small{display:block;font-style:normal;font-size:13px;color:var(--soft);margin-top:4px}#better .bt-v a{color:var(--acc)}'
   +'@media(hover:hover){#better .dots li:hover{box-shadow:0 0 0 2px var(--card),0 0 0 4px color-mix(in srgb,var(--acc) 45%,transparent)}}';
  document.head.append(st);
  const panel=document.createElement('div');panel.className='bt-p';panel.setAttribute('aria-live','polite');
  while(list.nextSibling)panel.append(list.nextSibling);
  const hint=document.createElement('p');hint.className='bt-h';hint.textContent='Tap any verse to read it.';
  box.append(hint,panel);
  const own=[...panel.childNodes],ch=+((/Hebrews\s+(\d+)/.exec(document.querySelector('h1')?.textContent||'')||[])[1]||0);
  const ver=()=>{const b=document.querySelector('[data-ver="bsb"]');return b&&!b.hidden?'bsb':'kjv'};
  const files={},load=v=>files[v]||(files[v]=fetch(new URL('../../bible/'+v+'/heb.json',location.href)).then(r=>{if(!r.ok)throw 0;return r.json()}).catch(e=>{delete files[v];throw e}));
  const esc=s=>s.replace(/[&<>]/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;'})[c]);
  const mark=(s,[w,n])=>{let k=0;return esc(s).replace(new RegExp('\\b'+w+'\\b','gi'),m=>++k===n?'<mark>'+m+'</mark>':m)};
  let sel=null,ask=0;
  function show(){
    pills.forEach((p,i)=>p.setAttribute('aria-pressed',String(sel===null?(p.classList.contains('on')&&+B[i][0].split(':')[0]===ch):i===sel)));
    if(sel===null){panel.replaceChildren(...own);return}
    const [ref,les,day,title,hk,hb,note]=B[sel],reached=pills[sel].classList.contains('on'),v=ver(),me=++ask;
    const head=`<p class="bt-k">${sel+1} of 13 · Hebrews ${ref} · ${reached?'Lesson '+les:'coming in Lesson '+les+', '+day}</p><p><b>${title}</b></p>`;
    const tail=reached&&note?`<p>${note}</p>`:'';
    panel.innerHTML=head+'<div class="bt-v">…</div>'+tail;
    const [c,n]=ref.split(':').map(Number),esv='https://www.esv.org/Hebrews+'+ref+'/';
    load(v).then(d=>{if(me!==ask)return;panel.querySelector('.bt-v').innerHTML=`${mark(d.c[c-1][n-1],v==='bsb'?hb:hk)}<small>${v==='bsb'?'Berean Standard Bible':'King James Version'} · <a href="${esv}" target="_blank" rel="noopener">Read in ESV</a></small>`})
     .catch(()=>{if(me===ask)panel.querySelector('.bt-v').innerHTML=`<small><a href="${esv}" target="_blank" rel="noopener">Read Hebrews ${ref} in ESV</a></small>`});
  }
  pills.forEach((p,i)=>{
    p.setAttribute('role','button');p.tabIndex=0;
    p.setAttribute('aria-label',`Hebrews ${B[i][0]}: ${B[i][3]}${p.classList.contains('on')?'':', coming in Lesson '+B[i][1]}`);
    const go=()=>{sel=sel===i?null:i;show()};
    p.addEventListener('click',go);p.addEventListener('keydown',e=>{if(e.key==='Enter'||e.key===' '){e.preventDefault();go()}});
  });
  list.setAttribute('role','group');
  const b=document.querySelector('[data-ver="bsb"]');if(b)new MutationObserver(()=>{if(sel!==null)show()}).observe(b,{attributes:true,attributeFilter:['hidden']});
  show();
}
}
</script>
