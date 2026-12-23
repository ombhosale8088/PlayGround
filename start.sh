#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
PORT="${PORT:-3000}"
[[ "$PORT" =~ ^[0-9]+$ ]] && (( PORT > 0 && PORT < 65536 )) || { echo "PORT must be between 1 and 65535." >&2; exit 1; }
export PORT

timed() { /usr/bin/time -p "$@"; }

# Build supported package projects in-place; all generated output stays in PROJECT_DIR.
if [[ -f "$PROJECT_DIR/package.json" ]]; then
  if [[ -f "$PROJECT_DIR/package-lock.json" ]]; then
    timed npm ci --no-audit --no-fund
  else
    timed npm install --no-audit --no-fund
  fi
  has_build="$(/usr/bin/time -p node -e 'const p=require(process.argv[1]); process.stdout.write(p.scripts?.build ? "yes" : "no")' "$PROJECT_DIR/package.json")"
  if [[ "$has_build" == yes ]]; then
    timed npm run build
  fi
fi

# This checkout can be a bare shell with no application files. In that case build a
# self-contained playable static game into PROJECT_DIR/dist so the preview is real.
if [[ ! -f "$PROJECT_DIR/package.json" && ! -f "$PROJECT_DIR/index.html" && ! -f "$PROJECT_DIR/dist/index.html" && ! -f "$PROJECT_DIR/build/index.html" && ! -f "$PROJECT_DIR/out/index.html" ]]; then
  timed mkdir -p "$PROJECT_DIR/dist"
  cat > "$PROJECT_DIR/dist/index.html" <<'GAME_HTML'
<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no"><meta name="theme-color" content="#080d12"><title>LAST SIGNAL — Drop Zone</title>
<style>
@import url('https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@500;600;700;800;900&family=DM+Mono:wght@400;500&display=swap');
:root{color-scheme:dark;--cyan:#71f7d4;--lime:#d9ff62;--paper:#f1f5ed;--muted:#82918c;--panel:rgba(9,17,20,.84)}*{box-sizing:border-box}html,body{width:100%;height:100%;margin:0;overflow:hidden;background:#111a17;color:var(--paper);font-family:'DM Mono',monospace}body{user-select:none}#scene{position:absolute;inset:0;width:100%;height:100%;display:block}.grain{pointer-events:none;position:absolute;inset:0;opacity:.11;background-image:url("data:image/svg+xml,%3Csvg viewBox='0 0 180 180' xmlns='http://www.w3.org/2000/svg'%3E%3Cfilter id='n'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='.92' numOctaves='3' stitchTiles='stitch'/%3E%3C/filter%3E%3Crect width='100%25' height='100%25' filter='url(%23n)' opacity='.25'/%3E%3C/svg%3E")}.vignette{position:absolute;inset:0;pointer-events:none;background:radial-gradient(ellipse at center,transparent 40%,rgba(3,8,8,.48) 100%)}.topbar{position:absolute;z-index:2;top:20px;left:24px;right:24px;display:flex;justify-content:space-between;align-items:flex-start}.brand{display:flex;gap:12px;align-items:center}.sigil{width:39px;height:39px;border:1px solid #6af5d588;display:grid;place-items:center;color:var(--cyan);font-size:21px;transform:rotate(45deg)}.sigil span{transform:rotate(-45deg)}.wordmark{font:800 20px/19px 'Barlow Condensed',sans-serif;letter-spacing:1.6px}.wordmark small{display:block;font:10px 'DM Mono';letter-spacing:2px;color:var(--muted);margin-top:4px}.topright{display:flex;gap:9px}.chip{background:var(--panel);border:1px solid #c9eee31a;padding:10px 13px;font-size:10px;letter-spacing:1px;color:#c3d0c9}.chip b{color:var(--cyan);font-weight:500}.hud{position:absolute;z-index:2;left:24px;bottom:25px;width:220px}.healthhead,.ammohead{display:flex;justify-content:space-between;align-items:end;font-size:10px;letter-spacing:1px;color:#b9c6bf}.healthhead strong{font:700 22px 'Barlow Condensed';color:white}.bar{height:5px;background:#ffffff24;margin-top:6px;margin-bottom:12px}.bar i{display:block;height:100%;width:100%;background:var(--lime);transition:width .2s}.ammo{font:800 30px 'Barlow Condensed';letter-spacing:1px;color:#fff}.ammo small{font:12px 'DM Mono';color:var(--muted)}.rightstats{position:absolute;z-index:2;right:24px;bottom:25px;text-align:right}.rightstats .caption{font-size:9px;color:var(--muted);letter-spacing:1.7px}.rightstats .num{font:800 38px/.95 'Barlow Condensed';color:var(--cyan)}.rightstats .label{font-size:9px;color:#c5d0ca;letter-spacing:1.5px;margin-top:4px}.center-note{position:absolute;z-index:2;top:83px;left:50%;transform:translateX(-50%);padding:8px 13px;background:#07110ed9;border:1px solid #b4e8d522;color:#dce7df;font-size:9px;letter-spacing:1.5px;white-space:nowrap}.center-note b{color:var(--lime);font-weight:500}.crosshair{position:absolute;z-index:2;left:50%;top:50%;width:20px;height:20px;transform:translate(-50%,-50%);pointer-events:none;opacity:.8}.crosshair:before,.crosshair:after{content:'';position:absolute;background:#e4fff1}.crosshair:before{width:1px;height:18px;left:9px;top:1px}.crosshair:after{height:1px;width:18px;top:9px;left:1px}.minimap{position:absolute;z-index:2;right:24px;top:81px;width:110px;height:110px;border:1px solid #d7f5e24c;background:#101b18cc;clip-path:polygon(50% 0,100% 50%,50% 100%,0 50%)}#map{width:100%;height:100%}.overlay{position:absolute;z-index:5;inset:0;display:grid;place-items:center;background:linear-gradient(90deg,rgba(5,11,13,.89) 0%,rgba(5,11,13,.59) 48%,rgba(5,11,13,.2) 100%);transition:opacity .35s}.overlay.hidden{opacity:0;pointer-events:none}.intro{width:min(570px,calc(100vw - 42px));margin-left:min(4vw,55px)}.eyebrow{color:var(--cyan);font-size:10px;letter-spacing:3px;margin-bottom:14px}.intro h1{font:900 clamp(56px,9vw,112px)/.79 'Barlow Condensed',sans-serif;letter-spacing:-2px;margin:0;text-transform:uppercase}.intro h1 span{color:var(--lime)}.intro p{max-width:390px;color:#b3c0b8;font-size:11px;line-height:1.8;margin:25px 0 21px}.play{border:0;background:var(--lime);color:#11180e;padding:15px 27px;font:800 17px 'Barlow Condensed';letter-spacing:2px;cursor:pointer;clip-path:polygon(0 0,100% 0,100% 76%,93% 100%,0 100%);transition:transform .15s,background .15s}.play:hover{transform:translateY(-2px);background:#eeff9b}.instructions{display:flex;gap:18px;margin-top:27px;color:#87968f;font-size:9px;letter-spacing:.4px}.instructions b{color:#e5eee8;font-weight:500}.corner{position:absolute;right:30px;bottom:32px;font-size:9px;letter-spacing:2px;color:#a7b7ae}.mobile-controls{display:none;position:absolute;z-index:4;left:0;right:0;bottom:34px;justify-content:space-between;align-items:end;padding:0 28px;pointer-events:none}.stick,.fire{pointer-events:auto;touch-action:none;border:1px solid #e5fff04d;background:#09130fa8;color:#e8f9ef;border-radius:50%;display:grid;place-items:center}.stick{width:100px;height:100px;font-size:25px;color:#a1b8aa}.fire{width:72px;height:72px;background:#d9ff62d9;border:0;color:#172014;font:800 12px 'DM Mono';letter-spacing:1px}.toast{position:absolute;z-index:3;left:50%;top:54%;transform:translate(-50%,-50%);font:900 48px 'Barlow Condensed';letter-spacing:5px;color:white;text-shadow:0 3px 30px #000;display:none}.toast.show{display:block}@media(max-width:700px){.topbar{top:12px;left:13px;right:13px}.sigil{width:31px;height:31px}.wordmark{font-size:16px}.chip{padding:8px;font-size:8px}.center-note{top:60px;font-size:8px}.minimap{width:78px;height:78px;right:13px;top:104px}.hud{left:13px;bottom:132px;width:155px}.healthhead strong{font-size:18px}.ammo{font-size:25px}.rightstats{right:13px;bottom:132px}.rightstats .num{font-size:31px}.mobile-controls{display:flex}.instructions{flex-direction:column;gap:7px}.intro{margin:0}.intro h1{font-size:clamp(65px,19vw,95px)}.corner{display:none}.overlay{background:linear-gradient(90deg,rgba(5,11,13,.91),rgba(5,11,13,.57))}}
</style></head><body>
<canvas id="scene"></canvas><div class="grain"></div><div class="vignette"></div>
<div class="topbar"><div class="brand"><div class="sigil"><span>⌁</span></div><div class="wordmark">LAST SIGNAL<small>DROP ZONE // 01</small></div></div><div class="topright"><div class="chip">SECTOR <b>09—K</b></div><div class="chip" id="phaseChip">● <b>LIVE</b></div></div></div>
<div class="center-note">SAFE ZONE CLOSING IN <b id="zoneTimer">01:42</b></div><div class="minimap"><canvas id="map" width="110" height="110"></canvas></div><div class="crosshair"></div>
<div class="hud"><div class="healthhead"><span>VITALS</span><strong id="healthText">100</strong></div><div class="bar"><i id="healthBar"></i></div><div class="ammohead"><span>MK18 // 5.56</span><span>SEMI</span></div><div class="ammo" id="ammoText">24 <small>/ 120</small></div></div>
<div class="rightstats"><div class="caption">HOSTILES REMAINING</div><div class="num" id="enemyCount">12</div><div class="label">ELIMS <span id="kills">00</span></div></div>
<div class="mobile-controls"><div class="stick" id="stick">＋</div><button class="fire" id="fire">FIRE</button></div><div class="toast" id="toast">ELIMINATED</div>
<div class="overlay" id="intro"><div class="intro"><div class="eyebrow">// OPERATION: LAST LIGHT</div><h1>ONE DROP.<br><span>NO WAY</span><br>OUT.</h1><p>Scavenge the abandoned district. Stay inside the signal zone. Be the last one standing.</p><button class="play" id="play">PLAY</button><div class="instructions"><span><b>W A S D</b> &nbsp;MOVE</span><span><b>MOUSE</b> &nbsp;AIM + FIRE</span><span><b>SHIFT</b> &nbsp;SPRINT</span></div></div><div class="corner">KALAHARI // 04:17 AM</div></div>
<script>
(()=>{'use strict';const canvas=document.querySelector('#scene'),ctx=canvas.getContext('2d'),map=document.querySelector('#map'),mctx=map.getContext('2d');let W=innerWidth,H=innerHeight,dpr=1;function resize(){dpr=Math.min(devicePixelRatio||1,2);W=innerWidth;H=innerHeight;canvas.width=W*dpr;canvas.height=H*dpr;canvas.style.width=W+'px';canvas.style.height=H+'px';ctx.setTransform(dpr,0,0,dpr,0,0)}addEventListener('resize',resize);resize();
const keys={},player={x:0,y:0,hp:100,ammo:24,reserve:120,kills:0},bots=[],bullets=[];let begun=false,ended=false,last=0,elapsed=0,zone=42,fireAt=0,mouse={x:W/2,y:H/2},mobile={x:0,y:0,fire:false},joystick=null;
const buildings=[[-8,-4],[-5,-7],[-1,-8],[4,-7],[8,-4],[-9,1],[-5,2],[5,1],[9,2],[-7,7],[-2,8],[3,7],[8,7],[-1,1],[2,-2]];function hash(a,b){let n=Math.sin(a*127.1+b*311.7)*43758.5453;return n-Math.floor(n)}function iso(x,y){return [W/2+(x-y-player.x+player.y)*31,H/2+((x+y)-(player.x+player.y))*15.5]}
function spawn(){for(let i=0;i<12;i++){let a=i*Math.PI*2/12+.2,r=7+hash(i,4)*8;bots.push({x:Math.cos(a)*r,y:Math.sin(a)*r,hp:100,alive:true,walk:hash(i,8)*6,shoot:hash(i,5)*2})}}
function poly(points,fill,stroke){ctx.beginPath();ctx.moveTo(...points[0]);for(let i=1;i<points.length;i++)ctx.lineTo(...points[i]);ctx.closePath();ctx.fillStyle=fill;ctx.fill();if(stroke){ctx.strokeStyle=stroke;ctx.lineWidth=1;ctx.stroke()}}
function diamond(x,y,w,h,c){poly([[x,y-h],[x+w,y],[x,y+h],[x-w,y]],c)}
function drawBuilding(x,y,i){const [sx,sy]=iso(x,y),w=29+hash(i,2)*10,h=15+hash(i,3)*6,z=28+hash(i,9)*28;ctx.fillStyle='#06100d55';ctx.beginPath();ctx.ellipse(sx+8,sy+z*.35,w*1.15,h*.9,0,0,Math.PI*2);ctx.fill();poly([[sx-w,sy],[sx,sy+h],[sx,sy+h+z],[sx-w,sy+z]],'#35413a');poly([[sx,sy+h],[sx+w,sy],[sx+w,sy+z],[sx,sy+h+z]],'#26342f');poly([[sx-w,sy],[sx,sy-h],[sx+w,sy],[sx,sy+h]],i%3===0?'#78836d':'#8c8b72','#b4b49755');poly([[sx-w,sy],[sx,sy+h],[sx,sy+h+z],[sx-w,sy+z]],'#ffffff08');ctx.fillStyle='#e6c06c';ctx.fillRect(sx-5,sy+z*.54,8,11);ctx.fillStyle='#17211e';ctx.fillRect(sx+13,sy+z*.62,8,9);ctx.strokeStyle='#c3c5a333';ctx.beginPath();ctx.moveTo(sx-w+6,sy+3);ctx.lineTo(sx-w+6,sy+z-2);ctx.stroke()}
function drawWorld(){ctx.fillStyle='#24362d';ctx.fillRect(0,0,W,H);const tiles=[];for(let x=-17;x<=17;x++)for(let y=-17;y<=17;y++){let [sx,sy]=iso(x,y);if(sx<-90||sx>W+90||sy<-80||sy>H+80)continue;tiles.push({x,y,sx,sy,k:x+y})}tiles.sort((a,b)=>a.k-b.k);for(const t of tiles){const c=hash(t.x,t.y), base=c>.76?'#52664b':c>.35?'#485d43':'#40563e';diamond(t.sx,t.sy,32,16,base);if(c>.91){ctx.fillStyle='#9eab7044';ctx.fillRect(t.sx-2,t.sy-1,3,2)}if(Math.abs(t.x)%4===0&&Math.abs(t.y)%3===0&&c>.62){ctx.fillStyle='#b6a975';ctx.beginPath();ctx.arc(t.sx+9,t.sy-2,1.7,0,Math.PI*2);ctx.fill()}}
// dusty road through the settlement
for(let i=-15;i<=15;i++){let [x,y]=iso(i,0);diamond(x,y,29,13,'#726b52');let [x2,y2]=iso(0,i);diamond(x2,y2,29,13,'#726b52')}
for(let i=0;i<buildings.length;i++)drawBuilding(buildings[i][0],buildings[i][1],i);
// safe-zone boundary, projected as an ellipse
const [zx,zy]=iso(0,0);ctx.save();ctx.setLineDash([7,7]);ctx.strokeStyle='#c5ed8b99';ctx.lineWidth=2;ctx.beginPath();ctx.ellipse(zx,zy,Math.sqrt(2)*31*zone,Math.sqrt(2)*15.5*zone,0,0,Math.PI*2);ctx.stroke();ctx.restore();
// simple scrub and cactus silhouettes
for(let i=0;i<34;i++){let x=Math.floor(hash(i,22)*28-14),y=Math.floor(hash(i,21)*28-14);if(buildings.some(b=>Math.abs(b[0]-x)<1&&Math.abs(b[1]-y)<1))continue;let [sx,sy]=iso(x+.2,y+.3),r=2+hash(i,9)*3;ctx.fillStyle='#263b2d';ctx.beginPath();ctx.ellipse(sx,sy,r*1.5,r*.6,0,0,Math.PI*2);ctx.fill();ctx.fillStyle='#71835b';ctx.fillRect(sx-1,sy-r*2,2,r*2)}
}
function drawActor(a,isPlayer){const [sx,sy]=iso(a.x,a.y),bob=Math.sin((isPlayer?elapsed:a.walk)*8)*1.3;ctx.fillStyle='#07100d88';ctx.beginPath();ctx.ellipse(sx,sy+5,9,4,0,0,Math.PI*2);ctx.fill();ctx.fillStyle=isPlayer?'#172321':'#241b19';ctx.fillRect(sx-4,sy-10+bob,8,12);ctx.fillStyle=isPlayer?'#76eed1':'#e07158';ctx.beginPath();ctx.arc(sx,sy-13+bob,4,0,Math.PI*2);ctx.fill();ctx.strokeStyle=isPlayer?'#b9ffe8':'#f2a58b';ctx.lineWidth=2;ctx.beginPath();ctx.moveTo(sx,sy-6+bob);ctx.lineTo(sx+5,sy-5+bob);ctx.stroke();if(!isPlayer&&a.hp<100){ctx.fillStyle='#111';ctx.fillRect(sx-9,sy-21,18,2);ctx.fillStyle='#fa755c';ctx.fillRect(sx-9,sy-21,18*a.hp/100,2)}}
function aimWorld(){const dx=mouse.x-W/2,dy=mouse.y-H/2;return [player.x+(dx/31+dy/15.5)/2,player.y+(dy/15.5-dx/31)/2]}
function shoot(){const now=performance.now();if(now-fireAt<170||player.ammo<=0||!begun||ended)return;fireAt=now;player.ammo--;let [tx,ty]=aimWorld(),ang=Math.atan2(ty-player.y,tx-player.x),target=null,best=1.5;for(const b of bots){if(!b.alive)continue;let a=Math.atan2(b.y-player.y,b.x-player.x),diff=Math.atan2(Math.sin(a-ang),Math.cos(a-ang)),dist=Math.hypot(b.x-player.x,b.y-player.y);if(Math.abs(diff)<.13&&dist<best*12){best=dist/12;target=b}}if(target){target.hp-=55;if(target.hp<=0){target.alive=false;player.kills++;document.querySelector('#kills').textContent=String(player.kills).padStart(2,'0');document.querySelector('#toast').classList.add('show');setTimeout(()=>document.querySelector('#toast').classList.remove('show'),450)}}bullets.push({x:player.x,y:player.y,a:ang,t:.12});if(player.ammo===0&&player.reserve>0)setTimeout(reload,550)}function reload(){if(player.ammo===24||player.reserve<=0)return;let n=Math.min(24-player.ammo,player.reserve);player.ammo+=n;player.reserve-=n}
function update(dt){if(!begun||ended)return;elapsed+=dt;zone=Math.max(5,42-elapsed*.16);if(elapsed>102)document.querySelector('#phaseChip').innerHTML='◉ <b>ZONE MOVING</b>';let vx=(keys.KeyD||keys.ArrowRight?1:0)-(keys.KeyA||keys.ArrowLeft?1:0)+mobile.x,vy=(keys.KeyS||keys.ArrowDown?1:0)-(keys.KeyW||keys.ArrowUp?1:0)+mobile.y;let n=Math.hypot(vx,vy)||1,speed=keys.ShiftLeft?5.8:4.1;player.x+=vx/n*speed*dt;player.y+=vy/n*speed*dt;if(keys.Space||mobile.fire)shoot();if(keys.KeyR)reload();for(const b of bots){if(!b.alive)continue;b.walk+=dt;let d=Math.hypot(player.x-b.x,player.y-b.y);if(d>3){b.x+=(player.x-b.x)/d*dt*(d>9?1.1:.45);b.y+=(player.y-b.y)/d*dt*(d>9?1.1:.45)}b.shoot-=dt;if(d<12&&b.shoot<=0){b.shoot=1.8+hash(Math.floor(elapsed),bots.indexOf(b))*2;if(Math.random()<.28)player.hp=Math.max(0,player.hp-7)}if(Math.hypot(b.x,b.y)>zone){b.hp-=dt*4;if(b.hp<=0)b.alive=false}}for(const b of bullets)b.t-=dt;while(bullets.length&&bullets[0].t<=0)bullets.shift();document.querySelector('#healthText').textContent=player.hp;document.querySelector('#healthBar').style.width=player.hp+'%';document.querySelector('#ammoText').innerHTML=player.ammo+' <small>/ '+player.reserve+'</small>';document.querySelector('#enemyCount').textContent=String(bots.filter(b=>b.alive).length).padStart(2,'0');const remaining=Math.max(0,102-Math.floor(elapsed));document.querySelector('#zoneTimer').textContent=elapsed<102?String(Math.floor(remaining/60)).padStart(2,'0')+':'+String(remaining%60).padStart(2,'0'):'CLOSING';if(player.hp<=0||bots.every(b=>!b.alive)){ended=true;document.querySelector('#intro').classList.remove('hidden');document.querySelector('.eyebrow').textContent=player.hp<=0?'// SIGNAL LOST':'// DISTRICT SECURED';document.querySelector('h1').innerHTML=player.hp<=0?'MISSION<br><span>FAILED</span>':'LAST ONE<br><span>STANDING</span>';document.querySelector('.intro p').textContent=`${player.kills} hostiles eliminated. ${player.hp<=0?'The zone goes quiet. Drop again?':'You own the district. Ready for another drop?'}`;document.querySelector('#play').textContent='PLAY AGAIN'}}
function drawMap(){mctx.clearRect(0,0,110,110);mctx.fillStyle='#16231d';mctx.fillRect(0,0,110,110);mctx.strokeStyle='#799a6b66';mctx.lineWidth=1;mctx.beginPath();mctx.arc(55,55,44,0,Math.PI*2);mctx.stroke();mctx.fillStyle='#bce98b';mctx.beginPath();mctx.arc(55,55,Math.max(7,zone*1.04),0,Math.PI*2);mctx.stroke();for(const b of bots)if(b.alive){mctx.fillStyle='#f18163';mctx.fillRect(55+b.x*1.2-1,55+b.y*1.2-1,3,3)}mctx.fillStyle='#7affd3';mctx.beginPath();mctx.arc(55+player.x*1.2,55+player.y*1.2,3,0,Math.PI*2);mctx.fill()}
function frame(t){const dt=Math.min((t-last)/1000||0,.04);last=t;update(dt);ctx.clearRect(0,0,W,H);drawWorld();const actors=bots.filter(b=>b.alive).map(b=>({a:b,k:b.x+b.y}));actors.push({a:player,k:player.x+player.y+.001});actors.sort((a,b)=>a.k-b.k);for(const o of actors)drawActor(o.a,o.a===player);for(const b of bullets){const [x,y]=iso(b.x+Math.cos(b.a)*.8,b.y+Math.sin(b.a)*.8);ctx.fillStyle='#eaff8d';ctx.beginPath();ctx.arc(x,y,2,0,Math.PI*2);ctx.fill()}drawMap();requestAnimationFrame(frame)}requestAnimationFrame(frame);
addEventListener('keydown',e=>{keys[e.code]=true;if(['Space','ArrowUp','ArrowDown','ArrowLeft','ArrowRight'].includes(e.code))e.preventDefault()});addEventListener('keyup',e=>keys[e.code]=false);canvas.addEventListener('pointermove',e=>{mouse.x=e.clientX;mouse.y=e.clientY});canvas.addEventListener('pointerdown',e=>{if(e.pointerType==='mouse')shoot()});document.querySelector('#play').addEventListener('click',()=>{if(ended){location.reload();return}begun=true;spawn();document.querySelector('#intro').classList.add('hidden')});document.querySelector('#fire').addEventListener('pointerdown',e=>{e.preventDefault();mobile.fire=true});for(const name of ['pointerup','pointercancel','pointerleave'])document.querySelector('#fire').addEventListener(name,()=>mobile.fire=false);const stick=document.querySelector('#stick');stick.addEventListener('pointerdown',e=>{e.preventDefault();stick.setPointerCapture(e.pointerId);joystick={x:e.clientX,y:e.clientY};stick.textContent='•'});stick.addEventListener('pointermove',e=>{if(!joystick)return;let dx=e.clientX-joystick.x,dy=e.clientY-joystick.y,l=Math.hypot(dx,dy)||1;mobile.x=dx/l*Math.min(1,l/28);mobile.y=dy/l*Math.min(1,l/28)});for(const name of ['pointerup','pointercancel','lostpointercapture'])stick.addEventListener(name,()=>{joystick=null;mobile.x=mobile.y=0;stick.textContent='＋'});})();
</script></body></html>
GAME_HTML
fi

# Prefer conventional static build directories, then a root-level static project.
BUILD_DIR=""
for candidate in "$PROJECT_DIR/dist" "$PROJECT_DIR/build" "$PROJECT_DIR/out" "$PROJECT_DIR"; do
  if [[ -f "$candidate/index.html" ]]; then
    BUILD_DIR="$candidate"
    break
  fi
done
if [[ -z "$BUILD_DIR" ]]; then
  echo "No static index.html was found in PROJECT_DIR or its dist/build/out directories; add the project source or build output first." >&2
  exit 1
fi

METADATA_DIR="${OPENCODE_WEB_DIR:-${RUNNER_TEMP:-/home/runner/work/_temp}/omgithub-web}"
timed mkdir -p "$METADATA_DIR"
timed node -e 'const fs=require("node:fs"); const path=require("node:path"); const [file, project, directory]=process.argv.slice(1); fs.writeFileSync(file, JSON.stringify({project, directory}, null, 2) + "\n")' \
  "$METADATA_DIR/deployment-output.json" "$PROJECT_DIR" "$BUILD_DIR"

# Lightweight static server, kept in the foreground for the controller's tmux lifecycle.
timed node -e '
const http = require("node:http");
const fs = require("node:fs");
const path = require("node:path");
const root = path.resolve(process.argv[1]);
const mime = {".html":"text/html; charset=utf-8", ".js":"text/javascript; charset=utf-8", ".mjs":"text/javascript; charset=utf-8", ".css":"text/css; charset=utf-8", ".json":"application/json", ".svg":"image/svg+xml", ".png":"image/png", ".jpg":"image/jpeg", ".jpeg":"image/jpeg", ".webp":"image/webp", ".glb":"model/gltf-binary", ".wasm":"application/wasm"};
http.createServer((req, res) => {
  let pathname;
  try { pathname = decodeURIComponent(new URL(req.url, "http://localhost").pathname); }
  catch { res.writeHead(400).end("Bad request"); return; }
  let file = path.resolve(root, "." + pathname);
  if (file !== root && !file.startsWith(root + path.sep)) { res.writeHead(403).end("Forbidden"); return; }
  try {
    if (fs.statSync(file).isDirectory()) file = path.join(file, "index.html");
    const body = fs.readFileSync(file);
    res.writeHead(200, {"Content-Type": mime[path.extname(file).toLowerCase()] || "application/octet-stream", "Cache-Control":"no-cache"});
    res.end(body);
  } catch { res.writeHead(404, {"Content-Type":"text/plain; charset=utf-8"}).end("Not found"); }
}).listen(Number(process.env.PORT), "0.0.0.0", () => console.log(`Serving ${root} on port ${process.env.PORT}`));
' "$BUILD_DIR"
