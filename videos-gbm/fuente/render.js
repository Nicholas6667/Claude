// node render.js DIR_AUDIO video|muestras [indice]
const {chromium}=require('playwright'),fs=require('fs'),{spawn}=require('child_process'),path=require('path');
const [dir,mode,ix]=process.argv.slice(2),TL=JSON.parse(fs.readFileSync(dir+'/tl.json'));
(async()=>{const b=await chromium.launch(),p=await b.newPage();p.on('pageerror',e=>{console.error(String(e));process.exit(1)});
await p.goto('file://'+path.join(__dirname,'escena.html'));for(const f of TL[0].id.includes('tacos')?['escenas2.js','escenas3.js']:TL[0].id.includes('conviene')?['escenas2.js']:[])await p.addScriptTag({path:path.join(__dirname,f)});await p.evaluate(async t=>{TL=t;await Promise.all([200,500,600,700,800].map(w=>document.fonts.load(w+' 40px B')))},TL);
if(mode=='muestras'){for(let v=0;v<TL.length;v++)for(const [i,e] of TL[v].escenas.entries())for(const [j,l] of e.L.entries()){const f=Math.floor((e.s+l.t+l.d*.96)*30);fs.writeFileSync(`${dir}/m_${v}_${i}${j}.jpg`,Buffer.from(await p.evaluate(([v,f])=>shot(v,f),[v,f]),'base64'))}}
else{const v=+ix,V=TL[v],out=`${dir}/${V.id}.mp4`;const ff=spawn('ffmpeg',['-y','-v','error','-f','image2pipe','-framerate','30','-c:v','mjpeg','-i','-','-i',`${dir}/${V.id}.wav`,'-c:v','libx264','-preset','veryfast','-crf','21','-pix_fmt','yuv420p','-vf','scale=out_color_matrix=bt709:out_range=tv','-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709','-af','loudnorm=I=-16:TP=-1.5','-ar','48000','-ac','2','-c:a','aac','-b:a','160k','-movflags','+faststart','-shortest',out],{stdio:['pipe','inherit','inherit']});
for(let f=0;f<V.frames;f++){if(!ff.stdin.write(Buffer.from(await p.evaluate(([v,f])=>shot(v,f),[v,f]),'base64')))await new Promise(r=>ff.stdin.once('drain',r))}ff.stdin.end();await new Promise(r=>ff.on('close',r));console.log(out)}
await b.close()})()
