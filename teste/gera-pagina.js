// Junta duas saidas de "rodar.ps1 -Completo" (a da versao antiga e a da nova) na pagina animada.
// Uso: node gera-pagina.js antiga.txt nova.txt pagina.html ../docs/simulacoes.html
const fs=require('fs');const [,,a,b,mod,sai]=process.argv;const le=f=>fs.readFileSync(f,'utf8').split(/\r?\n/).filter(l=>l.startsWith('TRACO ')).map(l=>JSON.parse(l.slice(6)));
const A=le(a),B=le(b);const D=B.map((x,i)=>({...x,antigo:A[i].pagos,antigoCerto:A[i].certo}));
const t=fs.readFileSync(mod,'utf8');if(!t.includes('/*DADOS*/[]'))throw Error('modelo');fs.writeFileSync(sai,t.replace('/*DADOS*/[]',()=>JSON.stringify(D).replace(/</g,'\\u003c')));console.log(fs.statSync(sai).size);