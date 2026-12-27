import { AD_LIMITS, DEFAULT_AD_SETTINGS, type AdSettings } from './adSettings';

type View =
  | { nonce: string; view: 'login'; configured: boolean }
  | { nonce: string; view: 'settings'; ads: AdSettings; updatedAt: string | null }
  | { nonce: string; view: 'error' };

const STYLE = `
*{box-sizing:border-box}
body{margin:0;background:#f3f6fb;color:#111827;font:16px/1.5 -apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,sans-serif}
main{max-width:640px;margin:0 auto;padding:24px 16px 120px}
.login{max-width:400px;padding-top:12vh}
header{display:flex;justify-content:space-between;align-items:center;gap:16px;margin-bottom:20px}
h1{font-size:26px;line-height:1.2;margin:0}
h2{font-size:18px;margin:0 0 4px}
section,form.card{background:#fff;border:1px solid #dde3ec;border-radius:16px;padding:20px;margin-bottom:16px}
p{margin:0}.muted{color:#5b6472;font-size:14px}
.row{display:flex;justify-content:space-between;align-items:center;gap:16px;min-height:56px;padding:10px 0;border-top:1px solid #edf0f5}
h2+.row{margin-top:8px}section>.row:first-child{border-top:0;padding:0}
.row span b{display:block;font-weight:600}
.row small{display:block;color:#5b6472;font-size:14px}
input[type=email],input[type=password],input[type=text]{width:100%;font:inherit;padding:12px;border:1px solid #aeb8c7;border-radius:10px;margin:4px 0 14px;background:#fff}
select{font:inherit;padding:10px 12px;border:1px solid #aeb8c7;border-radius:10px;background:#fff;color:inherit;min-width:130px}
label.field{display:block;font-weight:600;font-size:15px}
input.switch{appearance:none;-webkit-appearance:none;flex:none;width:52px;height:32px;border-radius:16px;background:#aeb8c7;position:relative;cursor:pointer;margin:0;transition:background .15s}
input.switch:before{content:"";position:absolute;top:3px;left:3px;width:26px;height:26px;border-radius:50%;background:#fff;transition:transform .15s}
input.switch:checked{background:#166534}
input.switch:checked:before{transform:translateX(20px)}
button{font:inherit;font-weight:700;border-radius:12px;padding:12px 20px;border:1px solid transparent;cursor:pointer;min-height:48px;white-space:nowrap;flex:none}
button.main{background:#345488;color:#fff}
button.plain{background:#fff;border-color:#aeb8c7;color:#111827}
button:disabled{opacity:.5;cursor:default}
:focus-visible{outline:3px solid #4e80c4;outline-offset:2px}
fieldset{border:0;padding:0;margin:0;min-width:0}fieldset:disabled{opacity:.5}
.bar{position:fixed;left:0;right:0;bottom:0;background:#fff;border-top:1px solid #dde3ec;padding:12px 16px}
.bar div{max-width:608px;margin:0 auto;display:flex;align-items:center;gap:12px}
.bar p{flex:1;font-size:14px}
@media(max-width:480px){.bar div{flex-wrap:wrap}.bar p{flex:1 0 100%}.bar button{flex:1}main{padding-bottom:160px}}
.bad{color:#b42318;font-weight:600}.good{color:#166534;font-weight:600}
`;

const LOGIN_SCRIPT = `
const form=document.querySelector('form'),msg=document.getElementById('msg'),btn=form.querySelector('button');
form.addEventListener('submit',async e=>{
  e.preventDefault();btn.disabled=true;msg.textContent='';
  try{
    const r=await fetch('/api/admin/login',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({email:form.email.value,password:form.password.value})});
    if(r.ok){location.replace('/admin');return}
    msg.textContent=(await r.json().catch(()=>({}))).error||'Could not log in. Try again.';
  }catch{msg.textContent='No connection. Try again.'}
  btn.disabled=false;
});`;

const SETTINGS_SCRIPT = `
const data=JSON.parse(document.getElementById('data').textContent);
const $=id=>document.getElementById(id),names=Object.keys(data.defaults),msg=$('msg'),save=$('save');
let saved=data.ads;
const el=n=>document.querySelector('[name="'+n+'"]');
const read=()=>Object.fromEntries(names.map(n=>[n,el(n).type==='checkbox'?el(n).checked:Number(el(n).value)]));
const same=(a,b)=>names.every(n=>a[n]===b[n]);
function fill(s){for(const n of names){const x=el(n);if(x.type==='checkbox'){x.checked=s[n];continue}
  if(![...x.options].some(o=>Number(o.value)===s[n]))x.add(new Option(x.dataset.unit?s[n]+' '+x.dataset.unit:s[n],s[n]));x.value=s[n]}update()}
function say(t,c){msg.textContent=t;msg.className=c||''}
function update(){const s=read();$('all').disabled=!s.adsEnabled;$('full').disabled=!s.fullScreenEnabled;$('peak').disabled=!s.peakEnabled;
  const bad=s.peakEnabled&&s.peakStartHour===s.peakEndHour,dirty=!same(s,saved);
  save.disabled=!dirty||bad;say(bad?'Peak start and end must be different.':dirty?'You have changes that are not saved.':'No unsaved changes.',bad?'bad':'')}
function stamp(t){$('when').textContent=t?'Last changed '+new Date(t).toLocaleString():'Never changed. The app uses its normal settings.'}
document.addEventListener('change',update);
$('reset').addEventListener('click',()=>fill(data.defaults));
$('logout').addEventListener('click',async()=>{await fetch('/api/admin/logout',{method:'POST'}).catch(()=>{});location.replace('/admin')});
window.addEventListener('beforeunload',e=>{if(!same(read(),saved))e.preventDefault()});
save.addEventListener('click',async()=>{
  save.disabled=true;say('Saving...');
  try{
    const r=await fetch('/api/admin/ad-settings',{method:'PUT',headers:{'Content-Type':'application/json'},body:JSON.stringify(read())});
    const b=await r.json().catch(()=>({}));
    if(!r.ok){say(b.error||'Could not save. Try again.','bad');save.disabled=false;return}
    saved=b.ads;fill(saved);stamp(b.updatedAt);say('Saved. Phones pick this up when the app is next opened.','good');
  }catch{say('No connection. Your changes are not saved.','bad');save.disabled=false}
});
fill(saved);stamp(data.updatedAt);`;

function toggle(name: keyof AdSettings, title: string, note: string): string {
  return `<label class="row"><span><b>${title}</b><small>${note}</small></span><input class="switch" type="checkbox" role="switch" name="${name}"></label>`;
}

function choice(name: keyof AdSettings, title: string, note: string, options: [number, string][], unit = ''): string {
  const items = options.map(([value, label]) => `<option value="${value}">${label}</option>`).join('');
  return `<label class="row"><span><b>${title}</b><small>${note}</small></span><select name="${name}" data-unit="${unit}">${items}</select></label>`;
}

const ANSWERS: [number, string][] = [3, 5, 8, 10, 12, 15, 20, 25, 30, 40, 50].map((n) => [n, `${n} answers`]);
const SECONDS: [number, string][] = [60, 120, 180, 300, 600, 900].map((n) => [n, n === 60 ? '1 minute' : `${n / 60} minutes`]);
const HOURS: [number, string][] = Array.from({ length: 24 }, (_, h) => [h, `${h % 12 || 12} ${h < 12 ? 'am' : 'pm'}`]);

function settingsBody(ads: AdSettings, updatedAt: string | null): string {
  // "<" is escaped so the data can never close the script element.
  const data = JSON.stringify({ ads, updatedAt, defaults: DEFAULT_AD_SETTINGS }).replace(/</g, '\\u003c');
  return `<main>
<header><div><h1>App ads</h1><p class="muted" id="when"></p></div><button class="plain" id="logout" type="button">Log out</button></header>
<section>${toggle('adsEnabled', 'Ads in the app', 'Turns every ad in the iPhone app on or off.')}</section>
<fieldset id="all">
<section><h2>Full-screen ads</h2>
${toggle('fullScreenEnabled', 'Show full-screen ads', 'They cover the screen between questions.')}
<fieldset id="full">
${choice('answersBetweenAds', 'How often', `One ad after this many answers. ${AD_LIMITS.answers.min} is the lowest.`, ANSWERS, 'answers')}
${choice('minSecondsBetweenAds', 'Shortest gap', 'Never two full-screen ads closer than this.', SECONDS, 'seconds')}
${toggle('fullScreenAfterScore', 'After sending a score', 'One ad after a score goes to the leaderboard.')}
${toggle('peakEnabled', 'Different setting at peak hours', 'Uses California time.')}
<fieldset id="peak">
${choice('peakStartHour', 'Peak starts', '', HOURS)}
${choice('peakEndHour', 'Peak ends', '', HOURS)}
${choice('peakAnswersBetweenAds', 'How often at peak', 'A lower number means more ads.', ANSWERS, 'answers')}
</fieldset></fieldset></section>
<section><h2>Smaller ads</h2>
${toggle('bannersEnabled', 'Banner ads', 'The strip on the test, flashcard and progress screens.')}
${toggle('nativeEnabled', 'Ads under questions and flashcards', 'The card shown below the answers.')}
</section></fieldset>
<p class="muted">These settings work in app version 2.3 and later. Ads on the website, including the blog inside the app, do not change.</p>
</main>
<div class="bar"><div><p id="msg" role="status"></p><button class="plain" id="reset" type="button">Normal settings</button><button class="main" id="save" type="button">Save</button></div></div>
<script type="application/json" id="data">${data}</script>`;
}

function loginBody(configured: boolean): string {
  if (!configured) return `<main class="login"><section><h1>Admin</h1><p>Login is not set up yet.</p></section></main>`;
  return `<main class="login"><form class="card" method="post" action="/api/admin/login"><h1>Admin login</h1><br>
<label class="field">Email<input type="email" name="email" autocomplete="username" required maxlength="200"></label>
<label class="field">Password<input type="password" name="password" autocomplete="current-password" required maxlength="200"></label>
<button class="main" type="submit">Log in</button> <p id="msg" class="bad" role="alert"></p></form></main>`;
}

export function adminPageHtml(options: View): string {
  const { nonce } = options;
  let body: string;
  let script = '';
  if (options.view === 'login') {
    body = loginBody(options.configured);
    if (options.configured) script = LOGIN_SCRIPT;
  } else if (options.view === 'settings') {
    body = settingsBody(options.ads, options.updatedAt);
    script = SETTINGS_SCRIPT;
  } else {
    body = `<main class="login"><section><h1>Settings could not load</h1><p>The database did not answer. The app keeps its last settings. Reload this page in a minute.</p></section></main>`;
  }
  return `<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="robots" content="noindex,nofollow"><title>Admin</title><style nonce="${nonce}">${STYLE}</style></head><body>${body}${script ? `<script nonce="${nonce}">${script}</script>` : ''}</body></html>`;
}
