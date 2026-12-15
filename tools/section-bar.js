<script>
/* Section bar: the row of section links stays pinned at the top while you read (on every screen size), highlights the section you're in, and slides sideways to keep that link in view. */
{
const nav=document.querySelector('nav.toc');
if(nav){
  const st=document.createElement('style');
  st.textContent='nav.toc{position:sticky;top:0;z-index:5;transition:box-shadow .2s}'
  +'nav.toc.stuck{box-shadow:0 8px 16px -12px rgb(0 0 0/.45)}'
  +'nav.toc a[aria-current],nav.toc a[aria-current]:hover{background:color-mix(in srgb,var(--acc) 18%,transparent);box-shadow:inset 0 0 0 1px color-mix(in srgb,var(--acc) 45%,transparent)}'
  +'@media(hover:none){nav.toc a:hover:not([aria-current]):not(:focus-visible){background:transparent}}' /* a tapped link keeps its hover look on phones */
  +'@media(max-width:899px){nav.toc{padding-block:4px}nav.toc a{min-height:42px}}';
  document.head.append(st);
  const links=[...nav.querySelectorAll('a[href^="#"]')].map(a=>[a,document.getElementById(decodeURIComponent(a.hash.slice(1)))]).filter(x=>x[1]);
  const calm=matchMedia('(prefers-reduced-motion: reduce)');
  let cur=null,user=0,raf=0;
  /* a swipe on the row itself wins: don't slide it for a moment after the reader touches it */
  ['pointerdown','touchstart','wheel'].forEach(t=>nav.addEventListener(t,()=>{user=Date.now()},{passive:true}));
  /* jumps land each heading just below the pinned row */
  const pad=()=>{document.documentElement.style.scrollPaddingTop=(nav.offsetHeight+16)+'px'};
  function update(){
    raf=0;
    const nb=nav.getBoundingClientRect();
    const stuck=nb.top<=0.5&&scrollY>0;
    nav.classList.toggle('stuck',stuck);
    let a=null;
    if(stuck){
      for(const [l,el] of links)if(el.getBoundingClientRect().top<=nb.bottom+24)a=l;
      if(links.length&&innerHeight+scrollY>=document.documentElement.scrollHeight-2)a=links[links.length-1][0];
    }
    if(a===cur)return;
    if(cur)cur.removeAttribute('aria-current');
    cur=a;
    if(!a)return;
    a.setAttribute('aria-current','location');
    if(nav.scrollWidth>nav.clientWidth+1&&Date.now()-user>1500)
      nav.scrollTo({left:Math.max(0,a.offsetLeft-(nav.clientWidth-a.offsetWidth)/2),behavior:calm.matches?'auto':'smooth'});
  }
  const req=()=>{if(!raf)raf=requestAnimationFrame(update)};
  addEventListener('scroll',req,{passive:true});
  addEventListener('resize',()=>{pad();req()});
  pad();update();
}
}
</script>
