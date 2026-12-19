<script>
/* Chapter audio: a Listen button under the KJV/BSB switch reads the whole chapter aloud in the version chosen, lights up each verse as it is read, keeps going while you read the rest of the lesson (a small bar sits at the bottom of the screen), and switches version mid-chapter at the same verse. Nothing downloads until someone presses play. The page holds <div class="la" data-title data-kjv data-bsb data-tkjv data-tbsb data-dkjv data-dbsb>, filled in by tools/read-chapter.py. */
{
const box=document.querySelector('#text .la');
if(box&&box.dataset.kjv){
  const D=box.dataset,V=['kjv','bsb'],T={},LEN={},NAME={kjv:'KJV',bsb:'BSB'};
  V.forEach(v=>{T[v]=(D['t'+v]||'').split(',').map(Number).filter(n=>!isNaN(n));LEN[v]=+D['d'+v]||0});
  const st=document.createElement('style');
  st.textContent='.la{margin:-6px 0 18px}.la button{font:inherit;color:inherit;cursor:pointer;-webkit-tap-highlight-color:transparent}'
   +'.la-go{display:inline-flex;align-items:center;gap:10px;min-height:44px;padding:4px 18px 4px 6px;border-radius:999px;border:1px solid var(--line);background:var(--card)}'
   +'.la-go:focus-visible,.la-fl button:focus-visible{outline:2px solid var(--acc);outline-offset:2px}'
   +'.la-i{display:grid;place-items:center;width:34px;height:34px;border-radius:50%;background:var(--acc);color:var(--card)}.la-i svg{width:14px;height:14px;fill:currentColor}'
   +'.la-go b{font-weight:600}.la-go small{color:var(--soft);font-size:14px}'
   +'.la-p{display:flex;align-items:center;gap:10px;margin-top:10px}.la-p[hidden]{display:none}'
   +'.la-p input{flex:1;min-width:0;accent-color:var(--acc);height:28px;margin:0}.la-p span{font-size:14px;color:var(--soft);font-variant-numeric:tabular-nums;white-space:nowrap}'
   +'.v.la-now{background:color-mix(in srgb,var(--acc) 11%,transparent);box-shadow:0 0 0 8px color-mix(in srgb,var(--acc) 11%,transparent);border-radius:6px;transition:background .3s,box-shadow .3s}'
   +'.la-fl{position:fixed;left:50%;transform:translateX(-50%);bottom:max(14px,env(safe-area-inset-bottom));z-index:40;display:flex;align-items:center;gap:8px;max-width:calc(100% - 24px);padding:6px 8px 6px 6px;border-radius:999px;background:var(--card);border:1px solid var(--rim,var(--line));box-shadow:0 10px 30px rgb(0 0 0/.22);font-size:15px}'
   +'.la-fl[hidden]{display:none}.la-fl button{display:grid;place-items:center;width:40px;height:40px;border:0;border-radius:50%;background:transparent;flex:none}'
   +'.la-fl .la-i{width:40px;height:40px}.la-fl span{white-space:nowrap;overflow:hidden;text-overflow:ellipsis;padding-right:2px}.la-x svg{width:14px;height:14px;stroke:currentColor;stroke-width:2.2;fill:none}'
   +'@media(prefers-reduced-motion:reduce){.v.la-now{transition:none}}';
  document.head.append(st);
  const PLAY='<svg viewBox="0 0 14 14"><path d="M3 1.5v11l9.5-5.5z"/></svg>',PAUSE='<svg viewBox="0 0 14 14"><path d="M2.5 1.5h3.2v11H2.5zM8.3 1.5h3.2v11H8.3z"/></svg>';
  const fmt=s=>{s=Math.max(0,Math.round(s));return Math.floor(s/60)+':'+String(s%60).padStart(2,'0')};
  const ver=()=>{const b=document.querySelector('[data-ver="bsb"]');return b&&!b.hidden?'bsb':'kjv'};
  box.innerHTML=`<button type="button" class="la-go" aria-label="Listen to ${D.title}"><span class="la-i">${PLAY}</span><span><b>Listen</b> <small></small></span></button>`
   +`<div class="la-p" hidden><input type="range" min="0" step="0.1" value="0" aria-label="Position in ${D.title}"><span class="la-tm"></span></div>`;
  const go=box.querySelector('.la-go'),icon=go.querySelector('.la-i'),sub=go.querySelector('small'),bar=box.querySelector('.la-p'),rng=bar.querySelector('input'),tm=bar.querySelector('.la-tm');
  const fl=document.createElement('div');fl.className='la-fl';fl.hidden=true;
  fl.innerHTML=`<button type="button" class="la-i" aria-label="Pause">${PAUSE}</button><span></span><button type="button" class="la-x" aria-label="Stop listening"><svg viewBox="0 0 14 14"><path d="M3 3l8 8M11 3l-8 8"/></svg></button>`;
  document.body.append(fl);
  const flb=fl.querySelector('.la-i'),fls=fl.querySelector('span');
  const audio=new Audio();audio.preload='none';
  let cur=ver(),loaded='',seen=true,lit=null,want=null;
  const verseAt=(v,t)=>{let k=-1;T[v].forEach((s,i)=>{if(t>=s-0.05)k=i});return k};
  function light(){
    const k=loaded?verseAt(cur,audio.currentTime):-1,blk=document.querySelector(`[data-ver="${cur}"]`);
    const p=k<0||!blk?null:[...blk.querySelectorAll('.v')].find(e=>+(e.querySelector('sup')||{}).textContent===k+1)||null;
    if(p!==lit){if(lit)lit.classList.remove('la-now');if(p&&(!audio.paused||audio.currentTime>0))p.classList.add('la-now');lit=p}
    return k}
  function paint(){
    const len=audio.duration||LEN[cur],t=audio.currentTime,on=!audio.paused,started=loaded&&(on||t>0);
    icon.innerHTML=on?PAUSE:PLAY;go.setAttribute('aria-label',(on?'Pause ':'Listen to ')+D.title);
    sub.textContent=`${D.title} · ${NAME[cur]} · ${fmt(LEN[cur])}`;
    bar.hidden=!started;rng.max=len.toFixed(1);if(!rng.matches(':active'))rng.value=t.toFixed(1);tm.textContent=fmt(t)+' / '+fmt(len);
    const k=light();flb.innerHTML=on?PAUSE:PLAY;flb.setAttribute('aria-label',on?'Pause':'Play');
    fls.textContent=`${D.title} · ${NAME[cur]}${k>=0?' · v. '+(k+1):''}`;fl.hidden=!started||seen}
  function load(v,at,play){
    cur=v;loaded=D[v];audio.src=new URL(D[v],location.href).href;want=[at,play];audio.load();
    if('mediaSession' in navigator)try{navigator.mediaSession.metadata=new MediaMetadata({title:`${D.title} (${NAME[v]})`,artist:'Daily Bible',album:'Listen to the chapter'})}catch(e){}}
  audio.addEventListener('loadedmetadata',()=>{if(!want)return;const [at,play]=want;want=null;try{audio.currentTime=at}catch(e){}if(play)audio.play().catch(()=>{});paint()});
  function toggle(){
    const v=ver();
    if(!loaded||v!==cur){load(v,0,true);return}
    if(audio.paused){if(audio.ended)audio.currentTime=0;audio.play().catch(()=>{})}else audio.pause()}
  go.addEventListener('click',toggle);flb.addEventListener('click',toggle);
  fl.querySelector('.la-x').addEventListener('click',()=>{audio.pause();try{audio.currentTime=0}catch(e){}if(lit){lit.classList.remove('la-now');lit=null}paint();fl.hidden=true});
  rng.addEventListener('input',()=>{if(loaded){audio.currentTime=+rng.value;paint()}});
  ['play','pause','timeupdate','seeked','durationchange'].forEach(e=>audio.addEventListener(e,paint));
  audio.addEventListener('ended',()=>{if(lit){lit.classList.remove('la-now');lit=null}paint()});
  /* one sound at a time: starting the chapter pauses the animation, and the animation pauses the chapter */
  audio.addEventListener('play',()=>document.querySelectorAll('audio,video').forEach(m=>{if(m!==audio&&!m.paused)m.pause()}));
  document.addEventListener('play',e=>{if(e.target!==audio&&!audio.paused)audio.pause()},true);
  /* switching KJV/BSB while listening carries on at the same verse in the other version */
  const b=document.querySelector('[data-ver="bsb"]');
  if(b)new MutationObserver(()=>{const v=ver();if(!loaded||v===cur){paint();return}const k=Math.max(0,verseAt(cur,audio.currentTime)),play=!audio.paused;audio.pause();if(lit){lit.classList.remove('la-now');lit=null}load(v,T[v][k]||0,play);paint()}).observe(b,{attributes:true,attributeFilter:['hidden']});
  /* the small bar at the bottom shows only while the Listen button is out of sight */
  new IntersectionObserver(es=>{seen=es[0].isIntersecting;paint()}).observe(box);
  if('mediaSession' in navigator)try{
    navigator.mediaSession.setActionHandler('play',()=>audio.play());navigator.mediaSession.setActionHandler('pause',()=>audio.pause());
    navigator.mediaSession.setActionHandler('previoustrack',()=>{const k=verseAt(cur,audio.currentTime);audio.currentTime=T[cur][Math.max(0,k-1)]||0});
    navigator.mediaSession.setActionHandler('nexttrack',()=>{const k=verseAt(cur,audio.currentTime);if(k+1<T[cur].length)audio.currentTime=T[cur][k+1]});
  }catch(e){}
  paint();
}
}
</script>
