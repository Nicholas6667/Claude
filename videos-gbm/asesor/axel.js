// Dibuja a Axel. La página mueve window.Axel.habla y window.Axel.animo (-1 triste, 0 normal, 1 feliz).
{
window.Axel={habla:false,animo:0};const quieto=matchMedia('(prefers-reduced-motion:reduce)').matches;
const g=document.getElementById('axel').getContext('2d'),L=(p,c,w)=>{g.beginPath();p.forEach((a,i)=>i?g.lineTo(...a):g.moveTo(...a));g.strokeStyle=c;g.lineWidth=w;g.lineCap='round';g.stroke()},O=(x,y,a,b,c)=>{g.beginPath();g.ellipse(x,y,a,b,0,0,7);g.fillStyle=c;g.fill()};
let ale=0;
function axel(ms){const t=quieto?1:ms/1000;ale+=(Axel.animo-ale)*.12;const m=Axel.habla&&!quieto?Math.abs(Math.sin(t*11)*Math.sin(t*4.3+1)):0,sal=ale>.3?Math.abs(Math.sin(t*6))*22*ale:0;
 g.clearRect(0,0,640,640);g.save();g.translate(320,268+7*Math.sin(t*2)-sal);g.scale(1.02,1.02);
 g.save();g.translate(-60,250);g.rotate(.15*Math.sin(t*2.2));g.beginPath();g.moveTo(30,-50);g.bezierCurveTo(-90,-60,-190,-20,-215,60);g.bezierCurveTo(-130,60,-60,60,40,40);g.fillStyle='#f2738b';g.fill();g.restore();
 O(-62,318,40,24,'#f2738b');O(62,318,40,24,'#f2738b');O(0,205,105,122,'#ff8fa3');O(0,225,68,88,'#ffd0d6');
 for(const d of[-1,1]){g.save();g.translate(d*82,150);g.rotate(-d*(.45+.1*Math.sin(t*2.5)+Math.max(0,ale)*1.9));L([[0,0],[0,92]],'#ff8fa3',38);for(const k of[-1,0,1])O(k*14,112+(k?-4:4),10,10,'#ffb3c0');g.restore()}
 for(const d of[-1,1])for(let i=0;i<3;i++){g.save();g.translate(d*158,-70+i*52);g.rotate(d*(-.62+i*.45+.09*Math.sin(t*2.4+i*.8)-Math.min(0,ale)*.35));L([[0,0],[d*105,0]],'#e4536f',20);for(let k=1;k<6;k++){L([[d*k*20,0],[d*(k*20+12),-30+k*2]],'#ff5f7d',9);L([[d*k*20,0],[d*(k*20+12),30-k*2]],'#ff5f7d',9)}g.restore()}
 O(0,-15,192,138,'#ff8fa3');g.globalAlpha=.5;O(-122,34,34,20,'#ff5f7d');O(122,34,34,20,'#ff5f7d');g.globalAlpha=1;for(const[a,b]of[[-40,-118],[8,-128],[50,-112]])O(a,b,7,7,'#f2738b');
 const bl=t%3.7<.13&&!quieto?.12:1;for(const d of[-1,1]){g.save();g.translate(d*96,-32);g.scale(1,bl);O(0,0,27,27,'#0b2f38');O(14,-9,9,9,'#fff');O(-4,9,4,4,'#fff');g.restore();if(ale<-.2)L([[d*122,-78],[d*78,-94]],'#e4536f',8)}
 const ab=Math.max(m,ale>.4?.7:0);g.beginPath();if(ab>.12){g.moveTo(-46,26);g.quadraticCurveTo(0,38,46,26);g.quadraticCurveTo(38,34+ab*72,0,36+ab*72);g.quadraticCurveTo(-38,34+ab*72,-46,26);g.fillStyle='#7a1f36';g.fill();g.save();g.clip();O(0,40+ab*66,28,20,'#ff7d92');g.restore()}else{g.moveTo(-52,30);g.quadraticCurveTo(0,30+(ale<-.2?-14:26),52,30);g.strokeStyle='#7a1f36';g.lineWidth=8;g.lineCap='round';g.stroke()}
 g.restore();requestAnimationFrame(axel)}
requestAnimationFrame(axel);
}
