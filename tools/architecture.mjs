import * as THREE from 'three';
import fs from 'node:fs';
const shapes=[],labels=[],V=THREE.Vector3,Y=new V(0,1,0);
const amber='ffb543',cream='fff0ba',ink='160d23',peach='ef9262',pink='ff187a',blue='44eaff';
const round=x=>Math.round(x*10000)/10000;
function solid(x,y,z,w,h,d,c,m=0,rot=new THREE.Quaternion()){
 const matrix=new THREE.Matrix4().compose(new V(x,y,z),rot,new V(w,h,d));
 const e=matrix.elements;
 shapes.push([m,c,...[0,1,2,4,5,6,8,9,10,12,13,14].map(i=>round(e[i]))]);
}
function rod(a,b,r,c,m=1){
 const dir=b.clone().sub(a),h=dir.length(),mid=a.clone().lerp(b,.5);
 solid(mid.x,mid.y,mid.z,r,h+r*.23,r,c,m,new THREE.Quaternion().setFromUnitVectors(Y,dir.normalize()));
}
for(const s of [-1,1]){
 const club=s===1, color=club?pink:amber,alt=club?blue:cream;
 const f=(u,y,x,w,h,d,c,m=0)=>solid(s*x,y,36+s*u,d,h,w,c,m);
 const p=(u,y,x)=>new V(s*x,y,36+s*u);
 const line=(a,b,r,c,m=1)=>rod(p(...a),p(...b),r,c,m);
 const text=(u,y,x,str,sz,col)=>labels.push([s*x,y,36+s*u,-s*Math.PI/2,str,sz,col]);
 f(0,5.34,14.8,17.6,10.7,.75,club?'1e153e':'3e1622');
 f(0,1.79,14.24,5.97,3.61,.39,ink);
 for(let i=-2;i<=2;i++){
  f(i*1.07,1.68,14.01,1.01,3.19,.12,club?'283458':'704231');
  f(i*1.07-.49,1.69,13.917,.067,3.37,.043,alt,1);
  f(i*1.07+.31,1.49,13.88,.052,.67,.076,cream,1);
 }
 f(0,.03,12.91,4.4,.064,3.46,club?'6c1759':'9c1834');
 for(let side of [-1,1]){
  f(2.06*side,.072,12.91,.057,.024,3.47,alt,1);
  for(let j=0;j<7;j++){
   let u=side*(3.29+.73*j),h=9.33-j*.46;
   f(u,h/2,13.98,.56,h,.9,club?'3d2256':'7a4936');
   f(u,h/2,13.47,.085,h,.096,j%2?alt:color,1);
   f(u,h,13.84,.55,.16,.96,cream,1);
  }
  for(let j=0;j<4;j++){
   let u=side*(3.45+j*.88);
   f(u,1.84,13.45,.62,3.45,.31,ink);
   for(let k=0;k<10;k++)f(u, .42+k*.31,13.245,.44,.066,.06,(k+j)%3?color:alt,1);
  }
 }
 f(0,4.26,12.59,15.3,1.16,3.93,ink);
 for(let j=0;j<4;j++)f(0,3.76+j*.32,12.59,15.43,.078,4.03,j%2?color:alt,1);
 for(let j=-29;j<=29;j++){
  f(j*.253,4.23,10.54,.09,.102,.095,cream,1);
  for(let k=0;k<3;k++)f(j*.252,3.648,11.03+1.12*k,.096,.06,.099,alt,1);
 }
 f(0,6.34,13.08,12.84,3.14,.64,ink);
 f(0,7.847,12.72,12.94,.057,.063,alt,1);
 f(0,4.864,12.72,12.94,.057,.063,alt,1);
 text(0,6.59,12.68,club?'E C L I P S E':'A U R E A',1.46,alt);
 text(0,5.37,12.68,club?'N I G H T C L U B':'♦    C A S I N O    ♦',.399,color);
 for(let i=-16;i<=16;i++){
  const h=2.4+.39*Math.cos(i*.91)-.087*Math.abs(i);
  f(i*.38,7.94+h/2,13.944,.26,h,.22,club?'552555':'905432');
  f(i*.38,7.94+h/2,13.77,.07,h,.13,color,1);
 }
 if(club){
  for(let j=0;j<3;j++)for(let i=0;i<48;i++){
   let a=i*Math.PI/24,b=(i+1)*Math.PI/24,r=1.15+j*.18;
   line([r*Math.cos(a),9.55+r*Math.sin(a),13.31],[r*Math.cos(b),9.55+r*Math.sin(b),13.31],.077,j===1?pink:blue);
  }
 }else{
  for(let side of [-1,1])for(let j=0;j<3;j++){
   line([0,8+.16*j,13.29],[side*(2.1-.2*j),9.66,13.29],.085,alt);
   line([side*(2.1-.2*j),9.66,13.29],[0,11.37-.16*j,13.29],.085,color);
  }
 }
 for(let side of [-1,1]){
  const z=36+side*7.85;
  solid(s*12.98,7.66,z,2.56,7.04,.46,ink);
  for(let k of [-1,1]){
   solid(s*12.98,7.66,z+k*.28,2.63,.075,.09,color,1);
   solid(s*12.98,11.16,z+k*.28,2.63,.111,.09,alt,1);
   solid(s*12.98+k*1.23,7.66,z,.1,7.11,.62,color,1);
   labels.push([s*12.98,7.68,z+k*.34,k===1?0:Math.PI,(club?'CLUB':'PLAY').split('').join('\n'),1.1,alt]);
  }
 }
 for(let a=-3;a<=3;a++)for(let i=-9;i<=9;i++){
  const z=i*30+15;
  if(Math.abs(z-Math.round(z/100)*100)<14)continue;
  const x=a*100+s*11.33;
  solid(x,2.82,z,.119,5.64,.119,'5a485f');
  solid(x,.41,z,.28,.82,.28,'352036');
  solid(x, .78,z,.31,.073,.31,amber,1);
  rod(new V(x,5.04,z),new V(x-s*1.53,5.78,z),.126,'79656a',0);
  solid(x-s*1.79,5.78,z,1.04,.168,.41,'725b5b');
  solid(x-s*1.79,5.68,z,.95,.066,.36,cream,1);
 }
}
fs.mkdirSync('native',{recursive:true});
fs.writeFileSync('native/arches.json',JSON.stringify({shapes,labels}));
console.log('Venue decor',shapes.length,labels.length);
