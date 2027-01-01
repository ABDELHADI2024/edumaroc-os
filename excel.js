const enc=new TextEncoder(),dec=new TextDecoder(),xml=v=>esc(v).replaceAll('>','&gt;'),colName=i=>(i>=26?colName(Math.floor(i/26)-1):'')+String.fromCharCode(65+i%26)
function pack(files){
let head=[],central=[],offset=0
function bytes(...a){let b=[];for(let [n,w] of a)for(let j=0;j<w;j++)b.push(n>>>(8*j)&255);return new Uint8Array(b)}
for(let [path,value] of Object.entries(files)){
let name=enc.encode(path),data=typeof value=='string'?enc.encode(value):value,crc=-1
for(let b of data){crc^=b;for(let i=0;i<8;i++)crc=crc&1?(crc>>>1)^0xedb88320:crc>>>1}
let core=bytes([20,2],[2048,2],[0,4],[33,2],[~crc,4],[data.length,4],[data.length,4],[name.length,2],[0,2])
head.push(bytes([0x04034b50,4]),core,name,data)
central.push(bytes([0x02014b50,4],[20,2]),core,bytes([0,10],[offset,4]),name);offset+=30+name.length+data.length
}
let n=central.length/4;return new Blob([...head,...central,bytes([0x06054b50,4],[0,4],[n,2],[n,2],[central.reduce((v,x)=>v+x.length,0),4],[offset,4],[0,2])],{type:'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'})
}
async function unpack(buf){
let v=new DataView(buf),u=p=>v.getUint16(p,true),d=p=>v.getUint32(p,true),i=buf.byteLength-22,files=Object.create(null)
while(i>=0&&d(i)!=0x06054b50)i--
if(i<0)throw Error('Classeur XLSX attendu')
let p=d(i+16),size=0
for(let j=0;j<u(i+10);j++){
let n=u(p+28),path=dec.decode(new Uint8Array(buf,p+46,n)),l=d(p+42),start=l+30+u(l+26)+u(l+28),data=new Uint8Array(buf,start,d(p+20))
size+=d(p+24);if(size>40000000||j>2000)throw Error('Classeur trop volumineux')
if(u(p+10)==8)data=new Uint8Array(await new Response(new Blob([data]).stream().pipeThrough(new DecompressionStream('deflate-raw'))).arrayBuffer())
if(data.length!=d(p+24))throw Error('Compression incompatible')
files[path]=data;p+=46+n+u(p+30)+u(p+32)
}
return files}
const ns='http://schemas.openxmlformats.org/',mainNS=ns+'spreadsheetml/2006/main',relNS=ns+'officeDocument/2006/relationships',rels=(kind,path)=>'<Relationships xmlns="'+ns+'package/2006/relationships"><Relationship Id="rId1" Type="'+relNS+'/'+kind+'" Target="'+path+'"/></Relationships>'
function workbook(rows){return pack({
'[Content_Types].xml':'<Types xmlns="'+ns+'package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/><Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/></Types>',
'_rels/.rels':rels('officeDocument','xl/workbook.xml'),
'xl/workbook.xml':'<workbook xmlns="'+mainNS+'" xmlns:r="'+relNS+'"><sheets><sheet name="EduMaroc" sheetId="1" r:id="rId1"/></sheets></workbook>',
'xl/_rels/workbook.xml.rels':rels('worksheet','worksheets/sheet1.xml'),
'xl/worksheets/sheet1.xml':'<worksheet xmlns="'+mainNS+'"><cols><col min="1" max="20" width="24" customWidth="1"/></cols><sheetData>'+rows.map((row,i)=>'<row r="'+(i+1)+'">'+row.map((v,c)=>'<c r="'+colName(c)+(i+1)+'" '+(typeof v=='number'?'t="n"><v>'+v+'</v>':'t="inlineStr"><is><t>'+xml(v)+'</t></is>')+'</c>').join('')+'</row>').join('')+'</sheetData></worksheet>'})}
function download(blob,n){let a=document.createElement('a');a.href=URL.createObjectURL(blob);a.download=n+'.xlsx';a.click();setTimeout(()=>URL.revokeObjectURL(a.href),3000)}
let files,sheets,grid,activeSheet,preview,mode
function readBook(f){
files=f;let paths={};sheets=[]
parseXML(dec.decode(f['xl/_rels/workbook.xml.rels']),(n,a)=>{if(n=='Relationship')paths[a.Id]=a.Target.startsWith('/')?a.Target.slice(1):'xl/'+a.Target})
parseXML(dec.decode(f['xl/workbook.xml']),(n,a)=>{if(n=='sheet'&&f[paths[a['r:id']]])sheets.push([paths[a['r:id']],a.name])})
if(!sheets.length)throw Error('Aucune feuille lisible')}
function readSheet(path){
activeSheet=path;let strings=[],str='',capture=false,cell,formula=false;grid={}
if(files['xl/sharedStrings.xml'])parseXML(dec.decode(files['xl/sharedStrings.xml']),n=>{if(n=='si')str='';if(n=='t')capture=true},n=>{if(n=='si')strings.push(str);if(n=='t')capture=false},t=>{if(capture)str+=t})
parseXML(dec.decode(files[path]),(n,a)=>{if(n=='c'){cell=a;str='';formula=false}if(n=='f')formula=true;if(n=='v'||n=='t')capture=true},n=>{if(n=='v'||n=='t')capture=false;if(n=='c'&&cell?.r){let [,col,row]=cell.r.match(/^([A-Z]+)(\d+)$/);(grid[row]??={})[col]=formula?'#FORMULE':cell.t=='s'?strings[+str]:str;cell=null}},t=>{if(capture)str+=t})
}
function parseXML(str,open,close=()=>{},txt=()=>{}){
 const doc=new DOMParser().parseFromString(str,'application/xml')
 if(doc.querySelector('parsererror'))throw Error('Feuille illisible')
 function walk(n){
  if(n.nodeType===3){txt(n.nodeValue);return}
  if(n.nodeType!==1)return
  open(n.localName,Object.fromEntries([...n.attributes].map(a=>[a.name,a.value])))
  n.childNodes.forEach(walk);close(n.localName)
 }
 walk(doc.documentElement)
}
