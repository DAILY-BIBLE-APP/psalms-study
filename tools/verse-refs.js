<script>
/* Verse references: every Bible reference in the lesson becomes tappable and opens a bubble with the verse (KJV or BSB, following the switch). Verses of the lesson's own passage come from the page; the rest from ../../bible/<version>/<book>.json. */
{
const BK=[['gen','Genesis',50,'genesis gen gn'],['exod','Exodus',40,'exodus exod exo ex'],['lev','Leviticus',27,'leviticus lev lv'],['num','Numbers',36,'numbers num'],['deut','Deuteronomy',34,'deuteronomy deut deu dt'],['josh','Joshua',24,'joshua josh jos'],['judg','Judges',21,'judges judg jdg'],['ruth','Ruth',4,'ruth'],['1sam','1 Samuel',31,'1samuel 1sam 1sa'],['2sam','2 Samuel',24,'2samuel 2sam 2sa'],['1kgs','1 Kings',22,'1kings 1kgs 1ki 1kg'],['2kgs','2 Kings',25,'2kings 2kgs 2ki 2kg'],['1chr','1 Chronicles',29,'1chronicles 1chron 1chr 1ch'],['2chr','2 Chronicles',36,'2chronicles 2chron 2chr 2ch'],['ezra','Ezra',10,'ezra ezr'],['neh','Nehemiah',13,'nehemiah neh'],['esth','Esther',10,'esther esth est'],['job','Job',42,'job'],['ps','Psalm',150,'psalm psalms ps pss psa'],['prov','Proverbs',31,'proverbs prov prv'],['eccl','Ecclesiastes',12,'ecclesiastes eccles eccl ecc qoh'],['song','Song of Songs',8,'songofsongs songofsolomon song'],['isa','Isaiah',66,'isaiah isa'],['jer','Jeremiah',52,'jeremiah jer'],['lam','Lamentations',5,'lamentations lam'],['ezek','Ezekiel',48,'ezekiel ezek eze ezk'],['dan','Daniel',12,'daniel dan'],['hos','Hosea',14,'hosea hos'],['joel','Joel',3,'joel'],['amos','Amos',9,'amos'],['obad','Obadiah',1,'obadiah obad'],['jonah','Jonah',4,'jonah'],['mic','Micah',7,'micah mic'],['nah','Nahum',3,'nahum nah'],['hab','Habakkuk',3,'habakkuk hab'],['zeph','Zephaniah',3,'zephaniah zeph'],['hag','Haggai',2,'haggai hag'],['zech','Zechariah',14,'zechariah zech'],['mal','Malachi',4,'malachi mal'],['matt','Matthew',28,'matthew matt mt'],['mark','Mark',16,'mark mk mrk'],['luke','Luke',24,'luke lk'],['john','John',21,'john jn jhn'],['acts','Acts',28,'acts'],['rom','Romans',16,'romans rom'],['1cor','1 Corinthians',16,'1corinthians 1cor 1co'],['2cor','2 Corinthians',13,'2corinthians 2cor 2co'],['gal','Galatians',6,'galatians gal'],['eph','Ephesians',6,'ephesians eph'],['phil','Philippians',4,'philippians phil php'],['col','Colossians',4,'colossians col'],['1thess','1 Thessalonians',5,'1thessalonians 1thess 1th'],['2thess','2 Thessalonians',3,'2thessalonians 2thess 2th'],['1tim','1 Timothy',6,'1timothy 1tim 1ti'],['2tim','2 Timothy',4,'2timothy 2tim 2ti'],['titus','Titus',3,'titus tit'],['phlm','Philemon',1,'philemon phlm phm'],['heb','Hebrews',13,'hebrews heb'],['jas','James',5,'james jas'],['1pet','1 Peter',5,'1peter 1pet 1pe 1pt'],['2pet','2 Peter',3,'2peter 2pet 2pe 2pt'],['1john','1 John',5,'1john 1jn 1jo'],['2john','2 John',1,'2john 2jn 2jo'],['3john','3 John',1,'3john 3jn 3jo'],['jude','Jude',1,'jude'],['rev','Revelation',22,'revelation rev']];
const BY={},AL={};
for(const [id,name,ch,al] of BK){BY[id]={id,name,ch};for(const a of al.split(' '))AL[a]=id}
const book=t=>AL[t.replace(/[\s.]/g,'').toLowerCase()]||null;
/* The lesson's own passage, from its title ("Hebrews 1", "Psalm 2"), or from the line above the text. */
const L=(()=>{
  const tries=[document.querySelector('h1'),document.querySelector('#text .bk')];
  for(const el of tries){const m=el&&/((?:[123]\s?)?[A-Z][a-z]+(?: of [A-Z][a-z]+)?)\.?\s+(\d{1,3})(?![\d:])/.exec(el.textContent);if(m&&book(m[1]))return{b:book(m[1]),c:+m[2]}}
  return null;
})();
const own={};
for(const p of document.querySelectorAll('[data-ver] .v')){
  const ver=p.closest('[data-ver]').dataset.ver,s=p.querySelector('sup'),n=parseInt(s&&s.textContent,10);
  if(!n)continue;
  const q=p.cloneNode(true);q.querySelectorAll('sup,button').forEach(x=>x.remove());
  const lines=[...q.children].filter(x=>x.tagName==='SPAN').map(x=>x.textContent.trim()).filter(Boolean);
  (own[ver]=own[ver]||{})[n]=(lines.length?lines.join(' '):q.textContent).replace(/\s+/g,' ').trim();
}
const ownMax=Math.max(0,...Object.keys(own.kjv||own.bsb||{}).map(Number));
/* Finding references. */
const START=/([Vv]v?\.\s?|[Vv]erses?\s+)(?=\d)|(LXX)\s+(?:(?:Psalms?|Pss?)\.?\s+)?(?=\d)|((?:[123]\s?)?(?:Song of (?:Songs|Solomon)|[A-Z][a-z]{1,14}))\.?\s+(?=\d)|(\d{1,3}:\d)/g;
const CV=/(\d{1,3}):(\d{1,3})([a-c](?![a-z]))?(?:\s?[–-]\s?(\d{1,3})(?::(\d{1,3}))?([a-c](?![a-z]))?)?/y;
const N=/(\d{1,3})([a-c](?![a-z]))?(?:\s?[–-]\s?(\d{1,3})([a-c](?![a-z]))?)?/y;
const SEP=/\s*([,;])\s*(?:and\s+)?|\s+(and)\s+/y;
const at=(re,s,i)=>{re.lastIndex=i;const m=re.exec(s),j=re.lastIndex;return m&&!/\d/.test(s[j]||'')&&!(s[j]===':'&&/\d/.test(s[j+1]||''))?m:null};
function chain(s,i,b,mode,chap){
  const out=[];let kind=mode==='v'?'v':null,first=true;
  const single=BY[b].ch===1;
  for(;;){
    let p=i,sep='';
    if(!first){SEP.lastIndex=i;const m=SEP.exec(s);if(!m)break;sep=m[1]||m[2];p=SEP.lastIndex}
    let r=null,m;
    if(mode!=='v'&&(m=at(CV,s,p))){
      const c1=+m[1],v1=+m[2],c2=m[5]?+m[4]:c1,v2=m[5]?+m[5]:m[4]?+m[4]:null;
      r={b,c1,v1,c2,v2:v2||v1,l1:m[3]||'',l2:m[6]||'',span:!!m[5]};chap=c2;kind='cv';i=CV.lastIndex;
    }else if((m=at(N,s,p))){
      if(!first&&/^\s+[A-Z0-9]/.test(s.slice(N.lastIndex,N.lastIndex+3)))break;
      const a=+m[1],z=m[3]?+m[3]:a;
      if(kind==='v'||kind==='cv'||single){
        if(kind==='cv'&&sep===';')break;
        const c=single?1:chap;if(!c)break;
        r={b,c1:c,v1:a,c2:c,v2:z,l1:m[2]||'',l2:m[4]||''};if(!kind)kind='v';
      }else{r={b,c1:a,v1:null,c2:z,v2:null};kind='c'}
      i=N.lastIndex;
    }else break;
    r.s=p;r.e=i;out.push(r);first=false;
  }
  return{out,end:i};
}
function ok(r){
  const B=BY[r.b];
  if(r.c1<1||r.c2<r.c1||r.c2>B.ch)return false;
  if(r.v1!=null&&(r.v1<1||r.v2<r.v1&&r.c2===r.c1))return false;
  if(L&&r.b===L.b&&r.c1===L.c&&r.c2===L.c){
    if(r.v1==null)return false; /* the lesson's own chapter, already on the page */
    if(ownMax&&r.v2>ownMax)return false;
  }
  return true;
}
function find(s){
  const res=[];START.lastIndex=0;let m;
  while((m=START.exec(s))){
    const k=m.index,pc=s[k-1]||' ';
    if(/[\p{L}\p{N}’'.:]/u.test(pc)){START.lastIndex=k+1;continue}
    const len=m[4]?0:m[0].length;
    if(m[2]){const x=chain(s,k+len,'ps','b',null);START.lastIndex=Math.max(k+1,x.end);continue}
    let x=null;
    if(m[3]){const b=book(m[3]);if(!b){const q=/[\d:–-]*[a-c]?/y;q.lastIndex=k+m[0].length;q.exec(s);START.lastIndex=Math.max(k+1,q.lastIndex);continue}x=chain(s,k+len,b,'b',null);if(x.out[0])x.out[0].s=k}
    else if(m[1]){if(!L){START.lastIndex=k+len;continue}x=chain(s,k+len,L.b,'v',L.c);if(x.out[0])x.out[0].s=k;x.out.forEach(r=>r.inl=1)}
    else{if(!L){START.lastIndex=k+1;continue}x=chain(s,k,L.b,'b',null);if(!x.out.length||x.out[0].v1==null){START.lastIndex=k+1;continue}}
    for(const r of x.out)if(ok(r))res.push(r);
    START.lastIndex=Math.max(k+1,x.end);
  }
  return res;
}
const label=r=>{
  const B=BY[r.b],nm=r.b==='ps'&&r.v1==null&&r.c2>r.c1?'Psalms':B.name;
  if(r.v1==null)return nm+' '+r.c1+(r.c2>r.c1?'–'+r.c2:'');
  const head=B.ch===1?'':r.c1+':';
  if(r.c2>r.c1)return nm+' '+head+r.v1+r.l1+'–'+r.c2+':'+r.v2+r.l2;
  return nm+' '+head+r.v1+r.l1+(r.v2>r.v1?'–'+r.v2+r.l2:r.l2&&r.l2!==r.l1?'–'+r.v2+r.l2:'');
};
/* Turn the references into buttons. */
const SKIP='h1,h2,button,a,svg,script,style,textarea,input,[role=img],.dots,.bk,.vt,[data-ver] .v,#text h3,.xr,.anim,.noref,.la,.la-fl';
const refs=new WeakMap();
for(const sec of document.querySelectorAll('section[id]:not(#memorize)')){
  const w=document.createTreeWalker(sec,NodeFilter.SHOW_TEXT,{acceptNode:n=>/\d/.test(n.data)&&!n.parentElement.closest(SKIP)?1:2});
  const nodes=[];while(w.nextNode())nodes.push(w.currentNode);
  for(const n of nodes){
    const s=n.data,found=find(s);if(!found.length)continue;
    const f=document.createDocumentFragment();let last=0;
    for(const r of found){
      if(r.s<last)continue;
      f.append(s.slice(last,r.s));
      const b=document.createElement('span');b.setAttribute('role','button');b.tabIndex=0;b.className='xref';b.textContent=s.slice(r.s,r.e);
      b.setAttribute('aria-haspopup','dialog');b.setAttribute('aria-expanded','false');
      r.label=label(r);if(b.textContent!==r.label)b.setAttribute('aria-label',r.label);
      refs.set(b,r);f.append(b);last=r.e;
    }
    f.append(s.slice(last));n.replaceWith(f);
  }
}
/* The bubble. */
const st=document.createElement('style');
st.textContent='.xref{all:unset;white-space:nowrap;cursor:pointer;text-decoration:underline dotted var(--acc);text-decoration-thickness:1.5px;text-underline-offset:.22em;border-radius:3px;-webkit-tap-highlight-color:transparent}'
+'.xref:hover,.xref[aria-expanded=true]{background:color-mix(in srgb,var(--acc) 15%,transparent)}.xref:focus-visible{outline:2px solid var(--acc);outline-offset:2px}'
+'.xr{position:absolute;z-index:60;box-sizing:border-box;background:var(--card);color:var(--ink);border:1px solid var(--rim,var(--line));border-radius:18px 14px 20px 12px;box-shadow:0 16px 40px rgb(0 0 0/.24),0 2px 6px rgb(0 0 0/.1);padding:12px 16px 10px;font:16px/1.58 "Source Serif 4",Georgia,serif;text-align:start;animation:xrin .16s ease-out}'
+'@keyframes xrin{from{opacity:0;transform:translateY(var(--xy,4px))}}@media(prefers-reduced-motion:reduce){.xr{animation:none}}'
+'.xr-t{position:absolute;width:14px;height:14px;background:var(--card);border:1px solid var(--rim,var(--line));transform:rotate(45deg)}'
+'.xr.dn .xr-t{top:-8px;border-right:0;border-bottom:0}.xr.up .xr-t{bottom:-8px;border-left:0;border-top:0}'
+'.xr-h{display:flex;align-items:center;gap:10px;position:relative}'
+'.xr-h h4{flex:1;margin:0;font:600 22px/1.2 "Cormorant Garamond",Georgia,serif}'
+'.xr-v{font-size:13px;letter-spacing:.06em;color:var(--soft);border:1px solid var(--line);border-radius:999px;padding:1px 8px}'
+'.xr-x{all:unset;flex:none;width:40px;height:40px;margin:-6px -10px -6px -4px;display:grid;place-items:center;border-radius:50%;cursor:pointer;color:var(--soft)}'
+'.xr-x:hover{color:var(--ink);background:color-mix(in srgb,var(--ink) 8%,transparent)}.xr-x:focus-visible{outline:2px solid var(--acc)}'
+'.xr-x svg{width:20px;height:20px;fill:none;stroke:currentColor;stroke-width:2.2;stroke-linecap:round}'
+'.xr-b{overflow:auto;overscroll-behavior:contain;margin-top:6px;position:relative}.xr-b p{margin:0 0 8px}'
+'.xr-b sup{font-size:13px;font-weight:600;color:var(--acc);margin-right:3px}'
+'.xr-c{margin:10px 0 2px;font:600 18px/1.2 "Cormorant Garamond",Georgia,serif;color:var(--soft)}.xr-c:first-child{margin-top:0}'
+'.xr-i{font-style:italic;color:var(--soft)}'
+'.xr-f{display:flex;justify-content:flex-end;margin-top:4px;padding-top:8px;border-top:1px dashed var(--line);font-size:14px;position:relative}'
+'.xr-f a{color:var(--acc);font-weight:600;text-decoration:none;display:inline-flex;align-items:center;gap:4px;min-height:32px}'
+'.xr-f svg{width:14px;height:14px;fill:none;stroke:currentColor;stroke-width:2.4;stroke-linecap:round;stroke-linejoin:round}';
document.head.append(st);
const box=document.createElement('div');box.className='xr';box.hidden=true;box.setAttribute('role','dialog');
box.innerHTML='<span class="xr-t"></span><div class="xr-h"><h4 id="xr-h"></h4><span class="xr-v"></span><button type="button" class="xr-x" aria-label="Close"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M6 6l12 12M18 6L6 18"/></svg></button></div><div class="xr-b"></div><div class="xr-f"><a target="_blank" rel="noopener">Read in ESV<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M8 16L16 8M9 8h7v7"/></svg></a></div>';
box.setAttribute('aria-labelledby','xr-h');document.body.append(box);
const $=s=>box.querySelector(s),body=$('.xr-b');
let cur=null,tok=0;
const ver=()=>{const b=document.querySelector('[data-ver="bsb"]');return b&&!b.hidden?'bsb':'kjv'};
const files={};
const load=(v,b)=>files[v+b]||(files[v+b]=fetch(new URL('../../bible/'+v+'/'+b+'.json',location.href)).then(r=>{if(!r.ok)throw 0;return r.json()}).catch(e=>{delete files[v+b];throw e}));
const esc=t=>t.replace(/[&<>"]/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]));
async function fill(r){
  const v=ver(),my=++tok;
  $('.xr-v').textContent=v.toUpperCase();$('h4').textContent=r.label;
  const a=$('.xr-f a');a.href='https://www.esv.org/'+encodeURIComponent(r.label.replace(/[a-c](?=$|–)/g,'').replace(/–/g,'-')).replace(/%20/g,'+').replace(/%3A/gi,':')+'/';
  const inl=L&&r.b===L.b&&r.c1===L.c&&r.c2===L.c&&own[v];
  let D=null;
  if(!inl){body.innerHTML='<p class="xr-i">Loading…</p>';place();try{D=await load(v,r.b)}catch(e){if(my===tok){body.innerHTML='<p class="xr-i">This passage couldn’t load. Check your connection and tap the reference again.</p>';place()}return}}
  if(my!==tok)return;
  let h='';
  for(let c=r.c1;c<=r.c2;c++){
    const vs=inl?own[v]:(D.c[c-1]||[]),max=inl?ownMax:vs.length;
    const from=r.v1==null||c>r.c1?1:r.v1,to=r.v1==null||c<r.c2?max:Math.min(r.v2,max);
    if(r.c2>r.c1)h+='<p class="xr-c">'+esc(BY[r.b].name+' '+c)+'</p>';
    if(r.v1==null&&D&&D.t&&D.t[c])h+='<p class="xr-i">'+esc(D.t[c])+'</p>';
    let p='';
    for(let n=from;n<=to;n++){const t=inl?vs[n]:vs[n-1];p+='<sup>'+n+'</sup>'+(t?esc(t):'<span class="xr-i">'+(v==='bsb'?'Not in the BSB’s main text; later manuscripts add this verse, and the KJV includes it.':'(Not found.)')+'</span>')+' '}
    h+=p?'<p>'+p.trim()+'</p>':'';
  }
  body.innerHTML=h||'<p class="xr-i">This reference isn’t in the '+v.toUpperCase()+' text.</p>';
  place();
}
function place(){
  if(!cur)return;
  const R=cur.btn.getBoundingClientRect(),W=Math.min(420,innerWidth-24);
  box.style.width=W+'px';body.style.maxHeight='380px';
  const nav=document.querySelector('nav.toc'),ns=nav&&getComputedStyle(nav).position==='sticky'?Math.max(0,nav.getBoundingClientRect().bottom):0;
  const H=box.offsetHeight,chrome=H-body.offsetHeight,below=innerHeight-R.bottom-14,above=R.top-ns-14;
  const dn=below>=H+10||(above<H+10&&below>=above);
  const room=(dn?below:above)-10-chrome;
  if(H+10>(dn?below:above))body.style.maxHeight=Math.max(110,Math.min(380,room))+'px';
  const h=box.offsetHeight,left=Math.max(12,Math.min(innerWidth-W-12,R.left+R.width/2-W/2));
  box.classList.toggle('dn',dn);box.classList.toggle('up',!dn);box.style.setProperty('--xy',dn?'-4px':'4px');
  box.style.left=(left+scrollX)+'px';box.style.top=((dn?R.bottom+10:R.top-10-h)+scrollY)+'px';
  $('.xr-t').style.left=Math.max(14,Math.min(W-28,R.left+R.width/2-left-7))+'px';
}
function show(btn,kb){
  if(cur)cur.btn.setAttribute('aria-expanded','false');
  cur={btn,r:refs.get(btn)};btn.setAttribute('aria-expanded','true');
  box.hidden=false;box.style.animation='none';void box.offsetWidth;box.style.animation='';
  fill(cur.r);if(kb)$('.xr-x').focus({preventScroll:true});
}
function hide(back){
  if(!cur)return;
  const b=cur.btn;cur=null;tok++;box.hidden=true;b.setAttribute('aria-expanded','false');
  if(back)b.focus({preventScroll:true});
}
document.addEventListener('click',e=>{
  const b=e.target.closest&&e.target.closest('.xref');
  if(b&&refs.has(b)){e.preventDefault();if(cur&&cur.btn===b)hide(false);else show(b,e.detail===0);return}
  if(cur&&!box.contains(e.target))hide(false);
});
$('.xr-x').addEventListener('click',()=>hide(true));
document.addEventListener('keydown',e=>{
  if(e.key==='Escape'&&cur)hide(true);
  const b=(e.key==='Enter'||e.key===' ')&&e.target.closest&&e.target.closest('.xref');
  if(b&&refs.has(b)){e.preventDefault();if(cur&&cur.btn===b)hide(true);else show(b,true)}
});
addEventListener('resize',()=>{if(cur)place()});
const again=()=>setTimeout(()=>{if(cur)fill(cur.r)},0);
document.querySelectorAll('.vt button').forEach(x=>x.addEventListener('click',again));
addEventListener('message',e=>{if(e.source===window.parent&&e.data&&e.data.psalmVersion)again()});
}
</script>
