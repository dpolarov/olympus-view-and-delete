// Static multilingual site; the existing docs/index.html is the shared source.
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const locales = require('./website_locales.json');
const root = '/olympus-view-and-delete/';
const base = 'https://dpolarov.github.io' + root;
const repo = 'https://github.com/dpolarov/olympus-view-and-delete';
const download = repo + '/releases/latest/download/';
const play = 'https://play.google.com/store/apps/details?id=com.flynew.photomanager';
const languages = Object.keys(locales);
const slug = l => l === 'en' ? '' : l.toLowerCase() + '/';
const url = l => base + slug(l);
const esc = s => String(s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;');
const json = x => JSON.stringify(x,null,2).replace(/</g,'\\u003c');
const replaceOne = (s,re,value) => {
  const match = s.match(re);
  assert(match, 'Missing template anchor: ' + re);
  return s.replace(re, () => value instanceof Function ? value(match) : value);
};
const section = (h,l) => {
  const match = h.match(new RegExp('<div id="lang-'+l+'" class="lang-section(?: active)?">([\\s\\S]*?)</div><!-- /lang-'+l+' -->'));
  assert(match, 'Missing locale '+l);
  return match[1];
};
const FAQ = t => '<h2 id="faq">'+esc(t.faq)+'</h2><div class="faq">'+t.questions.map(([q,a])=>'<div class="faq-item"><h3>'+esc(q)+'</h3><p>'+esc(a)+'</p></div>').join('')+'</div>';
const comparison = t => '<div class="advantage"><h2>'+esc(t.compare)+'</h2><p>'+esc(t.comparison)+'</p><ul>'+t.benefits.map(b=>'<li>'+esc(b)+'</li>').join('')+'</ul><p><a href="https://software.omsystem.com/oishare/en/">'+esc(t.official)+'</a></p></div>';
const guide = t => '<h2 id="guides">'+esc(t.guide)+'</h2><p>'+esc(t.guideText)+'</p>';
const releasePanel = (t,release,source) => '<p class="release-info">'+esc(t.version)+': <a href="'+repo+'/releases/latest">'+esc(release.tag_name)+'</a> · '+esc(t.development)+': '+esc(source)+'</p>';
const downloadCards = (t,l) => '<h2 id="dl-'+l+'">'+esc(t.download)+'</h2><p>'+esc(t.demo)+'</p><a class="play-install" href="'+play+'" data-analytics="google_play"><img src="img/google-play.png" width="135" height="135" alt="QR"><span>'+esc(t.play)+'</span></a><div class="downloads">'+[
 ['Android',download+'OlympusView-Android.apk',t.apk,t.direct,'download_android'],
 ['Windows',download+'OlympusView-Windows.zip',t.windows,t.direct,'download_windows'],
 ['macOS',download+'OlympusView-macOS.zip',t.mac,t.direct,'download_macos'],
 ['Web',base+'app/',t.web,'','open_web_app']
].map(([n,link,a,b,event])=>'<a href="'+link+'" class="download-card" data-analytics="'+event+'"><h3>'+n+'</h3><p>'+esc(a)+(b?'<br>'+esc(b):'')+'</p></a>').join('')+'</div>';
const codeBlock = commands => '<div class="code-block">'+commands.map(esc).join('<br>')+'</div>';
const cloneCommands = ['git clone '+repo+'.git','cd olympus-view-and-delete','flutter doctor','flutter pub get'];
const buildCommands = [
 ['androidBuild','flutter build apk --flavor github --debug'],
 ['windowsBuild','flutter build windows --release'],
 ['macBuild','flutter build macos --release'],
 ['webBuild','flutter build web --release']
];
const sourceBlock = t => '<div class="opensource"><h2>'+esc(t.source)+'</h2><p>'+esc(t.sourceText)+'</p><p><a href="'+repo+'">GitHub</a></p><p>'+esc(t.buildRequirements)+'</p><h3>'+esc(t.cloneHeading)+'</h3>'+codeBlock(cloneCommands)+'<h3>'+esc(t.runHeading)+'</h3>'+codeBlock(['flutter run --flavor github'])+'<h3>'+esc(t.buildHeading)+'</h3>'+buildCommands.map(([label,cmd])=>'<h4>'+esc(t[label])+'</h4>'+codeBlock([cmd])).join('')+'<p>'+esc(t.signingNote)+'</p><p><a href="'+repo+'#build-from-source">'+esc(t.buildDocs)+'</a></p></div>';
function newLocale(t,l,cameras,release,source) {
 const images=['gallery','connect','preview'];
 const cards=t.features.map(([n,d],i)=>'<div class="feature-card"><div class="feature-icon" aria-hidden="true">0'+(i+1)+'</div><h3>'+esc(n)+'</h3><p>'+esc(d)+'</p></div>').join('');
 const screenshots=images.map((n,i)=>'<div class="screenshot"><img src="img/'+n+'.jpg" alt="'+esc(t.captions[i])+'" width="300" height="533" loading="lazy"><div class="screenshot-caption">'+esc(t.captions[i])+'</div></div>').join('');
 const [name,email,message,send,success]=t.form;
 return '<section class="hero"><div class="hero-layout"><div class="hero-copy"><p class="hero-kicker"><span class="shutter-mark" aria-hidden="true"></span>'+esc(t.kicker)+'</p><h1>'+esc(t.h1)+' <span>'+esc(t.tail)+'</span></h1><p class="hero-description">'+esc(t.description)+'</p><div class="hero-actions"><a class="badge badge-primary" href="'+play+'" data-analytics="google_play">'+esc(t.play)+'</a><a href="#dl-'+l+'" class="badge badge-outline">'+esc(t.other)+'</a></div><p class="hero-meta">'+esc(t.free)+' · '+esc(t.platforms)+'</p></div><div class="hero-scene"><div class="hero-scene-top"><span class="scene-title">'+esc(t.gallery)+'</span><span class="scene-signal">Wi-Fi</span></div><div class="hero-device"><img src="img/gallery.jpg" alt="'+esc(t.gallery)+'" width="300" height="533" fetchpriority="high"></div><div class="hero-scene-bottom"><span>Camera WiFi Manager</span><span>'+esc(t.real)+'</span></div></div></div></section><div class="container">'+comparison(t)+'<h2 id="cameras">'+esc(t.cameraHeading)+'</h2><p>'+esc(t.compat)+'</p>'+cameras+'<h2 id="features">'+esc(t.featureHeading)+'</h2><div class="features">'+cards+'</div><h2>'+esc(t.screens)+'</h2><div class="screenshots">'+screenshots+'</div><h2>'+esc(t.how)+'</h2><ol class="steps">'+t.steps.map(s=>'<li>'+esc(s)+'</li>').join('')+'</ol>'+guide(t)+downloadCards(t,l)+releasePanel(t,release,source)+sourceBlock(t)+FAQ(t)+'<h2>'+esc(t.technical)+'</h2><p>'+esc(t.protocol)+'</p><h2 id="changelog-'+l+'">'+esc(t.changelog)+'</h2><p><a href="'+repo+'/releases/latest">'+esc(t.releaseNotes)+'</a> · <a href="'+base+'#changelog-en" hreflang="en">'+esc(t.history)+'</a></p><div class="feedback-form" id="feedback-'+l+'"><h2>'+esc(t.feedback)+'</h2><p class="form-desc">'+esc(t.feedbackDesc)+'</p><form action="https://formspree.io/f/xojkjpvl" method="POST" class="contact-form" data-lang="'+l+'"><div class="form-group"><label for="name-'+l+'">'+esc(name)+'</label><input id="name-'+l+'" name="name" required></div><div class="form-group"><label for="email-'+l+'">'+esc(email)+'</label><input type="email" id="email-'+l+'" name="email" required></div><div class="form-group"><label for="message-'+l+'">'+esc(message)+'</label><textarea id="message-'+l+'" name="message" required></textarea></div><input type="hidden" name="_subject" value="Camera WiFi Manager Feedback ('+l+')"><button type="submit" class="form-submit">'+esc(send)+'</button></form><div class="form-success">'+esc(success)+'</div></div></div>';
}
function oldLocale(h,t,l,release,source) {
 let s=section(h,l);
 s=replaceOne(s,/<h1>[\s\S]*?<\/h1>/,'<h1>'+esc(t.h1)+' <span>'+esc(t.tail)+'</span></h1>');
 s=replaceOne(s,/<p class="hero-meta">[\s\S]*?<\/p>/,'<p class="hero-meta">'+esc(t.free)+' · '+esc(t.platforms)+'</p>');
 s=replaceOne(s,/<div class="advantage">[\s\S]*?<\/div>/,comparison(t));
 s=replaceOne(s,/<h2>([^<]+)<\/h2>\s*<div class="cameras">/,m=>'<h2 id="cameras">'+m[1]+'</h2><p>'+esc(t.compat)+'</p><div class="cameras">');
 s=replaceOne(s,/<h2>([^<]+)<\/h2>\s*<div class="features">/,m=>'<h2 id="features">'+m[1]+'</h2><div class="features">');
 s=replaceOne(s,/<h2 id="dl-[^"]+">[\s\S]*?(?=<div class="opensource">)/,guide(t)+downloadCards(t,l)+releasePanel(t,release,source));
 s=replaceOne(s,/<div class="opensource">[\s\S]*?<\/div>\s*(?=<h2>)/,sourceBlock(t));
 if (s.includes('<div class="faq">')) {
   s=replaceOne(s,/<h2>[^<]+<\/h2>\s*<div class="faq">[\s\S]*?<\/div>\s*<\/div>\s*(?=<h2>)/,FAQ(t));
 } else {
   s=replaceOne(s,/<h2>Технічні деталі<\/h2>/,FAQ(t)+'<h2>Технічні деталі</h2>');
 }
 // Leave historical notes unchanged; only current product descriptions are adjusted.
 s=s.replace(/<p>Works on Android, Windows and in any browser\.[^<]*<\/p>/,'<p>Works on Android, Windows, macOS and compatible browsers.</p>');
 s=s.replace('class="badge badge-primary"','class="badge badge-primary" data-analytics="google_play"');
 return s;
}
function render(h,release,source,imageSizes={}) {
 assert(/^v\d+\.\d+\.\d+/.test(release.tag_name), 'Published release tag required');
 const style=h.match(/<style>[\s\S]*?<\/style>/)[0];
 const scripts=h.slice(h.indexOf('// Convert .changelog-version blocks'),h.lastIndexOf('</script>'));
 const cameraList=section(h,'en').match(/<div class="cameras">[\s\S]*?<\/div>\s*(?=<h2>)/)[0];
 const pages={};
 for (const l of languages) {
  const t=locales[l];
  let body=['en','ru','uk'].includes(l)?oldLocale(h,t,l,release,source):newLocale(t,l,cameraList,release,source);
  body=body.replace(/src="img\/(gallery|connect|preview)\.jpg"([^>]*?)width="\d+" height="\d+"/g,(_,n,attrs)=>{
   const size=imageSizes[n];
   return 'src="'+root+'img/'+n+(size?'.webp':'.jpg')+'"'+attrs+'width="'+(size?size[0]:300)+'" height="'+(size?size[1]:533)+'"';
  }).replace(/(src|href)="(img\/[^"]+)"/g,'$1="'+root+'$2"');
  const links=languages.map(x=>'<a href="'+url(x)+'" hreflang="'+x+'" lang="'+x+'"'+(x===l?' aria-current="page"':'')+' data-analytics="language_change">'+esc(locales[x].label)+'</a>').join('');
  const nav='<nav class="site-nav" aria-label="Camera WiFi Manager"><div class="site-nav-top"><a class="site-brand" href="'+url(l)+'">Camera WiFi Manager</a><div class="site-languages">'+links+'</div><details class="site-language-menu"><summary aria-label="'+esc(t.languageMenu+' · '+t.label)+'"><span>'+esc(t.languageShort)+'</span><span class="site-language-chevron" aria-hidden="true"></span></summary><div class="site-language-options">'+links+'</div></details><a class="site-github" href="'+repo+'">GitHub</a></div><div class="site-nav-links">'+t.nav.map((n,i)=>'<a href="#'+['features','cameras','guides','dl-'+l,'faq'][i]+'">'+esc(n)+'</a>').join('')+'</div></nav>';
  const alternate=languages.map(x=>'<link rel="alternate" hreflang="'+x+'" href="'+url(x)+'">').join('\n')+'\n<link rel="alternate" hreflang="x-default" href="'+base+'">';
  const schema={'@context':'https://schema.org','@graph':[
   {'@type':'WebSite','@id':base+'#website',url:base,name:'Camera WiFi Manager',inLanguage:languages},
   {'@type':'WebPage','@id':url(l)+'#page',url:url(l),name:t.title,description:t.desc,inLanguage:l,isPartOf:{'@id':base+'#website'},mainEntity:{'@id':base+'#app'}},
   {'@type':'SoftwareApplication','@id':base+'#app',name:'Camera WiFi Manager',alternateName:'Olympus View',description:t.desc,applicationCategory:'MultimediaApplication',operatingSystem:'Android, Windows, macOS, Web',url:base,downloadUrl:download+'OlympusView-Android.apk',softwareVersion:release.tag_name.slice(1),dateModified:release.published_at.slice(0,10),releaseNotes:repo+'/releases/tag/'+release.tag_name,sameAs:repo,isAccessibleForFree:true,offers:{'@type':'Offer',price:0,priceCurrency:'USD'},screenshot:base+'img/gallery.jpg'}
  ]};
  const head='<!DOCTYPE html>\n<html lang="'+l+'"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0"><title>'+esc(t.title)+'</title><meta name="description" content="'+esc(t.desc)+'"><meta name="robots" content="index, follow, max-image-preview:large"><meta name="theme-color" content="#141719"><link rel="canonical" href="'+url(l)+'">'+alternate+'<link rel="icon" type="image/svg+xml" href="'+root+'favicon.svg"><meta property="og:type" content="website"><meta property="og:site_name" content="Camera WiFi Manager"><meta property="og:title" content="'+esc(t.title)+'"><meta property="og:description" content="'+esc(t.desc)+'"><meta property="og:url" content="'+url(l)+'"><meta property="og:locale" content="'+({en:'en_US',ru:'ru_RU',uk:'uk_UA',de:'de_DE','zh-CN':'zh_CN'}[l])+'"><meta property="og:image" content="'+base+'img/og-preview.png"><meta name="twitter:card" content="summary_large_image"><meta name="twitter:title" content="'+esc(t.title)+'"><meta name="twitter:description" content="'+esc(t.desc)+'"><meta name="twitter:image" content="'+base+'img/og-preview.png"><link rel="describedby" href="'+base+'llms.txt"><script type="application/ld+json">'+json(schema)+'</script>'+style+'<link rel="stylesheet" href="'+root+'unslop.css"><script src="'+root+'particles.js" defer></script><script async src="https://www.googletagmanager.com/gtag/js?id=G-W01S13EG7K"></script><script>window.dataLayer=window.dataLayer||[];function gtag(){dataLayer.push(arguments)}gtag("js",new Date());gtag("config","G-W01S13EG7K");</script></head>';
  const legacy=l==='en'?'<script>(()=>{const u=new URL(location.href);const map='+json(Object.fromEntries(languages.map(x=>[x.toLowerCase(),url(x)])))+';const q=(u.searchParams.get("lang")||"").toLowerCase();if(map[q]&&q!=="en"){u.searchParams.delete("lang");const target=new URL(map[q]);target.search=u.search;target.hash=u.hash;location.replace(target.href)}})();</script>':'';
  const localizedScripts=scripts.replace(/'Copy'/g,JSON.stringify(t.copy)).replace(/'Copied'/g,JSON.stringify(t.copied)).replace(/'Error'/g,JSON.stringify(t.error)).replace(/alert\('(?:Error sending message|Network error)\. Please try again\.'\)/g,'alert('+JSON.stringify(t.formError)+')').replace("successDiv.style.display = 'block';","successDiv.style.display = 'block'; if (window.gtag) gtag('event','feedback_submit');");
  const analytics='<script>document.addEventListener("click",e=>{const a=e.target.closest("a[data-analytics]");if(a&&window.gtag)gtag("event",a.dataset.analytics,{page_language:document.documentElement.lang})});</script>';
  const footer='<footer><p>Camera WiFi Manager · <a href="'+repo+'">GitHub</a> · <a href="'+base+'privacy.html">'+esc(t.privacy)+'</a> · <a href="'+base+'llms.txt">llms.txt</a></p><p>'+esc(t.disclaimer)+'</p></footer>';
  pages[slug(l)+'index.html']=head+'<body>'+legacy+'<canvas id="site-particles" aria-hidden="true"></canvas>'+nav+'<main>'+body+'</main>'+footer+'<script>'+localizedScripts+'</script>'+analytics+'</body></html>\n';
 }
 return pages;
}
function check(pages) {
 const titles=new Set(), descriptions=new Set();
 for(const l of languages) {
  const h=pages[slug(l)+'index.html'];
  assert(h && h.includes('<html lang="'+l+'">'));
  assert.equal((h.match(/<h1>/g)||[]).length,1);
  assert.equal((h.match(/rel="canonical"/g)||[]).length,1);
  assert(h.includes('rel="canonical" href="'+url(l)+'"'));
  for(const other of languages) assert(h.includes('hreflang="'+other+'" href="'+url(other)+'"'));
  const title=h.match(/<title>(.*?)<\/title>/)[1], desc=h.match(/name="description" content="([^"]+)"/)[1];
  assert(!titles.has(title)&&!descriptions.has(desc)); titles.add(title);descriptions.add(desc);
  const schema=JSON.parse(h.match(/<script type="application\/ld\+json">([\s\S]*?)<\/script>/)[1]);
  assert(schema['@graph'].some(n=>n['@type']==='SoftwareApplication'&&n.softwareVersion&&n.releaseNotes));
  for(const id of ['features','cameras','guides','dl-'+l,'faq']) assert(h.includes('id="'+id+'"'),'missing '+l+' '+id);
  assert(h.includes(esc(locales[l].play)), "missing localized Play label "+l);
  assert(h.includes('src="'+root+'img/google-play.png"') && h.split('href="'+play+'"').length === 3, 'missing Google Play links or QR '+l);
  assert.equal((h.match(/class="download-card"/g)||[]).length,4);
  for(const cmd of [...cloneCommands,'flutter run --flavor github',...buildCommands.map(([,cmd])=>cmd)]) assert(h.includes(esc(cmd)),'missing build instruction '+l+' '+cmd);
  assert.equal((h.match(/class="camera-tag"/g)||[]).length,13);
  assert(h.includes('id="site-particles"')&&h.includes('class="contact-form"'));
  const mobileMenu=h.match(/<details class="site-language-menu">([\s\S]*?)<\/details>/);
  assert(mobileMenu && mobileMenu[1].includes('<summary aria-label="'), 'missing accessible mobile language selector '+l);
  assert.equal((mobileMenu[1].match(/data-analytics="language_change"/g)||[]).length, languages.length);
  assert.equal((mobileMenu[1].match(/aria-current="page"/g)||[]).length,1);
  for(const other of languages) assert(mobileMenu[1].includes('href="'+url(other)+'" hreflang="'+other+'"'), 'missing mobile language link '+other);

  for(const [,anchor] of h.matchAll(/href="#([^"]+)"/g)) assert(h.includes('id="'+anchor+'"'),'broken anchor '+l+' '+anchor);
  assert(!h.includes('OlympusView-Web.zip'), 'stale Web ZIP landing link');
  assert(!h.includes('switchLang('));
  if(['en','ru','uk'].includes(l)) {
   assert.equal((h.match(/<details class="changelog-version changelog-archive">/g)||[]).length,1);
   assert(h.includes('<h3>v1.3.10 —')&&h.includes('<h3>v1.0.0 —'));
  }
 }
}
function sitemap(lastmod) {
 const links=languages.map(l=>'<xhtml:link rel="alternate" hreflang="'+l+'" href="'+url(l)+'"/>').join('');
 return '<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:xhtml="http://www.w3.org/1999/xhtml">\n'+languages.map(l=>'<url><loc>'+url(l)+'</loc><lastmod>'+lastmod+'</lastmod>'+links+'<xhtml:link rel="alternate" hreflang="x-default" href="'+base+'"/></url>').join('\n')+'\n<url><loc>'+base+'privacy.html</loc><lastmod>2026-12-02</lastmod></url>\n</urlset>\n';
}
if(require.main===module){
 const [dir,releaseFile,source,lastmod]=process.argv.slice(2);
 assert(dir&&releaseFile&&source&&/^\d{4}-\d{2}-\d{2}$/.test(lastmod||''),'Usage: node scripts/generate_website.cjs _site release.json source-version YYYY-MM-DD');
 const release=JSON.parse(fs.readFileSync(releaseFile,'utf8'));
 const sizesPath=path.join(dir,'img','website-image-sizes.json');
 const sizes=fs.existsSync(sizesPath)?JSON.parse(fs.readFileSync(sizesPath,'utf8')):{};
 const pages=render(fs.readFileSync(path.join(dir,'index.html'),'utf8'),release,source,sizes);
 check(pages);
 for(const [name,html] of Object.entries(pages)){const dest=path.join(dir,name);fs.mkdirSync(path.dirname(dest),{recursive:true});fs.writeFileSync(dest,html);}
 fs.writeFileSync(path.join(dir,'sitemap.xml'),sitemap([lastmod,release.published_at.slice(0,10)].sort().pop()));
 // Update published-release notices in machine-readable source without claiming Play availability.
 const llms=path.join(dir,'llms.txt');
 const llmsText=fs.readFileSync(llms,'utf8').replace(/^Latest verified published release before this source update:.*$/m,'Latest published GitHub release: **'+release.tag_name+'**.');
 fs.writeFileSync(llms,llmsText);
 console.log('SEO checks passed: five standalone locales, canonical, hreflang, schema, download links and changelog archives.');
}
module.exports={render,check,sitemap};
