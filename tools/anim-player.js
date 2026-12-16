<script>
/* Animation player: plays a lesson's narrated animation (play button, captions, controls; the audio is the clock). The lesson holds <figure class="anim" data-audio="anim/<file>.mp3" data-title="…" data-sub="…"> with a <div class="an-stage"> around the scene's svg, and its scene script sets window.lessonScene = {total, cues: [[section, start, caption]], titles: {section: title}, render(t, still), targets: [[element, seconds]]}. */
{
const fig=document.querySelector('figure.anim'),S=window.lessonScene;
if(fig&&S&&fig.dataset.audio){
  const st=document.createElement('style');
  st.textContent='.anim{margin:22px 0 0;background:var(--card);border:1px solid var(--rim,var(--line));border-radius:22px 16px 24px 14px;overflow:hidden;padding:0}'
  +'.anim .an-stage{position:relative}.anim .an-stage svg{display:block;width:100%;height:auto}'
  +'.anim .an-veil{position:absolute;inset:0;display:grid;place-items:center;align-content:center;gap:10px;padding:16px;text-align:center;border:0;margin:0;width:100%;cursor:pointer;color:var(--ink);font:inherit;background:color-mix(in srgb,var(--card) 62%,transparent)}'
  +'.anim .an-veil b{font:600 clamp(24px,6vw,34px)/1.1 "Cormorant Garamond",Georgia,serif}.anim .an-veil span{font-size:15px;color:var(--soft)}'
  +'.anim .an-veil i{width:68px;height:68px;border-radius:50%;display:grid;place-items:center;background:var(--acc);color:var(--card);box-shadow:0 6px 18px rgb(0 0 0/.25)}'
  +'.anim .an-veil svg,.anim .an-ctl svg{width:28px;height:28px;fill:currentColor}'
  +'.anim .an-veil:focus-visible,.anim .an-ctl button:focus-visible,.anim .an-seek:focus-visible{outline:3px solid var(--acc);outline-offset:-3px}'
  +'.anim .an-cap{margin:0;padding:14px 18px 4px;min-height:8em;font-size:17px;line-height:1.5}'
  +'.anim .an-cap b{display:block;font:600 21px/1.2 "Cormorant Garamond",Georgia,serif;color:var(--acc);margin-bottom:4px}'
  +'.anim .an-ctl{display:flex;align-items:center;gap:10px;padding:4px 10px 8px}'
  +'.anim .an-ctl button{all:unset;flex:none;width:44px;height:44px;display:grid;place-items:center;border-radius:50%;cursor:pointer;color:var(--acc)}'
  +'.anim .an-ctl button:hover{background:color-mix(in srgb,var(--acc) 12%,transparent)}.anim .an-ctl svg{width:24px;height:24px}'
  +'.anim .an-seek{flex:1;height:44px;display:flex;align-items:center;cursor:pointer}'
  +'.anim .an-track{flex:1;height:6px;border-radius:3px;background:var(--line);overflow:hidden}.anim .an-fill{display:block;height:100%;width:0;background:var(--acc)}'
  +'.anim .an-tm{flex:none;font-size:14px;color:var(--soft);font-variant-numeric:tabular-nums}'
  +'.anim .an-snd[aria-pressed=false] .an-on,.anim .an-snd[aria-pressed=true] .an-off{display:none}'
  +'.anim figcaption{padding:2px 18px 14px;font-size:14px;line-height:1.45;color:var(--soft)}';
  document.head.append(st);
  const TOTAL=S.total,CUES=S.cues,TITLES=S.titles||{};
  const mmss=s=>Math.floor(s/60)+':'+String(Math.floor(s%60)).padStart(2,'0'),LEN=mmss(Math.ceil(TOTAL));
  const stage=fig.querySelector('.an-stage');
  const veil=document.createElement('button');veil.type='button';veil.className='an-veil';
  veil.innerHTML='<i><svg viewBox="0 0 24 24"><path d="M8 5.5v13l11-6.5z"/></svg></i><b></b><span></span>';
  veil.querySelector('b').textContent=fig.dataset.title||'';veil.querySelector('span').textContent=fig.dataset.sub||'';
  veil.setAttribute('aria-label','Play: '+(fig.dataset.title||'animation')+', '+(fig.dataset.sub||''));
  stage.append(veil);
  const cap=document.createElement('p');cap.className='an-cap';cap.setAttribute('aria-live','polite');
  const ctl=document.createElement('div');ctl.className='an-ctl';
  ctl.innerHTML='<button class="an-pp" type="button" aria-label="Play"><svg viewBox="0 0 24 24"><path class="an-pl" d="M8 5.5v13l11-6.5z"/><path class="an-pa" d="M7 5h3.5v14H7zM13.5 5H17v14h-3.5z" style="display:none"/></svg></button>'
   +'<div class="an-seek" role="slider" tabindex="0" aria-label="Position" aria-valuemin="0" aria-valuenow="0"><span class="an-track"><span class="an-fill"></span></span></div><span class="an-tm"></span>'
   +'<button class="an-snd" type="button" aria-pressed="true" aria-label="Sound on"><svg viewBox="0 0 24 24"><path d="M4 9.5h4l5-4v13l-5-4H4z"/><path class="an-on" d="M16 8.5a5 5 0 0 1 0 7M18.5 6a8.5 8.5 0 0 1 0 12" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/><path class="an-off" d="M16.5 9.5l5 5M21.5 9.5l-5 5" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg></button>';
  stage.after(cap,ctl);
  const audio=document.createElement('audio');audio.preload='none';audio.src=fig.dataset.audio;fig.append(audio);  /* downloads only when someone presses play */
  const pp=ctl.querySelector('.an-pp'),bar=ctl.querySelector('.an-seek'),fill=bar.querySelector('.an-fill'),tm=ctl.querySelector('.an-tm'),snd=ctl.querySelector('.an-snd');
  bar.setAttribute('aria-valuemax',Math.ceil(TOTAL));
  const calm=matchMedia('(prefers-reduced-motion: reduce)');
  let playing=false,raf=0,clock=null,lastCap=-1,here=0;
  /* while paused the page holds the position; while playing, the audio is the clock (a timer if the audio can't play) */
  const now=()=>!playing?here:clock?Math.min(TOTAL,clock.base+(performance.now()-clock.t0)/1000):Math.min(TOTAL,audio.currentTime);
  function paint(){
    const t=now();S.render(t,calm.matches);
    let k=-1;CUES.forEach((c,i)=>{if(t>=c[1]-0.15)k=i});
    if(k!==lastCap){cap.textContent='';if(k>=0){const ti=TITLES[CUES[k][0]];if(ti){const b=document.createElement('b');b.textContent=ti;cap.append(b)}cap.append(CUES[k][2])}lastCap=k}
    fill.style.width=(100*t/TOTAL).toFixed(2)+'%';bar.setAttribute('aria-valuenow',Math.round(t));
    tm.textContent=mmss(t>=TOTAL-0.05?Math.ceil(TOTAL):t)+' / '+LEN;
    if(playing){if(t>=TOTAL-0.02)stop(true);else raf=requestAnimationFrame(paint)}
  }
  function setBtn(){pp.setAttribute('aria-label',playing?'Pause':'Play');pp.querySelector('.an-pl').style.display=playing?'none':'';pp.querySelector('.an-pa').style.display=playing?'':'none'}
  function play(){
    veil.hidden=true;if(here>=TOTAL-0.05)here=0;
    clock=null;try{audio.currentTime=here}catch(e){}
    audio.muted=snd.getAttribute('aria-pressed')!=='true';
    playing=true;setBtn();
    const p=audio.play();
    if(p&&p.catch)p.catch(()=>{if(playing&&!clock)clock={base:here,t0:performance.now()}});
    cancelAnimationFrame(raf);raf=requestAnimationFrame(paint);
  }
  function stop(ended){here=ended?TOTAL:now();playing=false;clock=null;setBtn();cancelAnimationFrame(raf);audio.pause();paint()}
  function seek(s){
    s=Math.max(0,Math.min(TOTAL,s));lastCap=-2;
    if(!playing){here=s;paint();return}
    if(clock)clock={base:s,t0:performance.now()};else try{audio.currentTime=s}catch(e){}
  }
  veil.addEventListener('click',play);
  pp.addEventListener('click',()=>playing?stop():play());
  snd.addEventListener('click',()=>{const on=snd.getAttribute('aria-pressed')!=='true';snd.setAttribute('aria-pressed',on);snd.setAttribute('aria-label',on?'Sound on':'Sound off');audio.muted=!on});
  bar.addEventListener('click',e=>{const r=bar.getBoundingClientRect();veil.hidden=true;seek(TOTAL*(e.clientX-r.left)/r.width)});
  bar.addEventListener('keydown',e=>{if(e.key==='ArrowRight'||e.key==='ArrowLeft'){e.preventDefault();veil.hidden=true;seek(now()+(e.key==='ArrowRight'?5:-5))}});
  audio.addEventListener('ended',()=>{if(playing)stop(true)});
  audio.addEventListener('error',()=>{if(playing&&!clock)clock={base:now(),t0:performance.now()}});
  /* tap a part of the picture to jump to it */
  (S.targets||[]).forEach(([el,at])=>{const go=()=>{seek(Math.max(0,at-0.1));if(!playing)play()};
    el.addEventListener('click',go);el.addEventListener('keydown',e=>{if(e.key==='Enter'||e.key===' '){e.preventDefault();go()}})});
  /* stop talking once the animation is scrolled out of sight */
  const seen=new IntersectionObserver(es=>{for(const e of es)if(!e.isIntersecting&&playing)stop()},{threshold:0});seen.observe(fig);
  tm.textContent='0:00 / '+LEN;
  S.render(TOTAL,calm.matches);   /* the finished picture sits behind the play button */
}
}
</script>
