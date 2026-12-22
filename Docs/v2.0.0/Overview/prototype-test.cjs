// Node 20+ · standalone component and state tests. No browser or user database.
const fs = require('node:fs'),vm=require('node:vm'),assert=require('node:assert/strict')
const src=fs.readFileSync(__dirname+'/EnglishOS-2.0.html','utf8').split('<script>')[1].split('</script>')[0]
const storage={},elements={},events={}
const query=k=>elements[k]??={innerHTML:'',focus(){},showModal(){this.open=true},close(){this.open=false},scrollIntoView(){}}
const context=vm.createContext({document:{querySelector:query,body:{},addEventListener(k,f){events[k]=f}},window:{scrollTo(){},addEventListener(){}},innerWidth:1350,localStorage:{setItem(k,v){storage[k]=v},getItem(k){return storage[k]}},clearTimeout(){},setTimeout(){},URL,Blob,Audio:class{play(){this.onended?.();return Promise.resolve()}pause(){}}})
const run=s=>vm.runInContext(s,context,{timeout:2000})
run(src)
let count=0
function check(label,expr){assert.ok(run(expr),label);console.log('PASS',++count,label)}
function a(...seq){for(const x of seq)run('act('+JSON.stringify(x)+')')}
function input(id,value){events.input({target:{id,value,checked:true}})}
check('词表唯一编号、音频样本','words.length===5000 && new Set(words.map(x=>x[7])).size===5000 && domains.length===7 && lines.length===23')
for(let n=0;n<7;n++){a('nav:'+n);check('导航 '+n,"$('#view').innerHTML.length>200 && page==="+n)}
a('nav:0','lesson:0','pick:1','submit')
check('未播放不计分','!tmp.feedback&&!S.done[0]')
a('hear','submit','continue','hear','pick:1','submit','continue','pick:1','submit','continue','pick:0','submit','continue')
check('连续四项','arg===4&&dur()===28&&S.err.length===0')
a('bit:1','bit:4','exit','lesson:4')
check('断点','S.drafts[4].join("")==="14"')
a('bit:3','bit:0','bit:2','submit')
check('组句','tmp.feedback.ok')
a('continue','submit')
check('未自评不可记入','!tmp.feedback')
input('oral',true);a('submit','continue','pick:2','submit','continue')
input('write','Could you confirm the meeting time?');a('submit','continue','hear','pick:1','submit','continue')
check('九项完成且口语是自评','page===11&&dur()===60&&S.done[5]==="自评完成"&&S.done[7].includes("自评")')
a('nav:0','quiet','lesson:9');input('write','请确认');a('submit')
check('静默替代及空泛中文拦截','!plan().includes(5)&&plan().includes(9)&&!tmp.feedback')
for(const n of [5,15,30,60]){a('set:'+n);check('预算 '+n,'plan().reduce((s,i)=>s+tasks[i][4],0)==='+n)}
a('dict');input('query','confirmed');check('词形','tmp.id===10')
input('query','幂等的');check('中文','matches().some(i=>words[i][0]==="idempotent")')
input('query','xxyyzzyyx');check('空态','matches().length===0')
a('all','word:10','star:10');input('note','meeting');a('tab:3','nav:5')
check('收藏与持久化','S.stars.includes(10)&&JSON.parse(localStorage.getItem(key)).notes[10]==="meeting"')
a('nav:3','scene:1','respond:0');check('对话纠错','tmp.wrong')
a('respond:1','respond:0');check('两轮对话','S.sceneDone.includes(1)')
a('nav:4','ask:0');check('离线讲解','S.chat[0][1].includes("动词原形")')
a('reset','yes','lesson:0','hear','pick:0','submit','retry','pick:1','submit')
check('重做保留辅助','S.err.includes(0)&&!tmp.feedback.ok')
a('review','lesson:13','hear','pick:2','submit')
check('换题复练','!S.err.includes(0)')
a('nav:1','test','hear','pick:0','submit','continue','unsure','continue','pick:1','submit','continue')
check('起点路由','page===1&&S.level===1')
a('close','test','repeatTest','unsure','continue','unsure','continue','unsure','continue')
check('重复测评保留起点','S.level===1')
a('close','nav:1','level:1','course:1','lesson:5','silent')
check('课堂静默分支','arg===9&&S.quiet')
a('nav:6','reset','yes')
check('演示重置','Object.keys(S.done).length===0&&!S.stars.length')

a('nav:1')
for(let n=0;n<11;n++){a('mod:'+n);check('知识地图 '+n,"$('#view').innerHTML.includes('练习目标') && tmp.mod==="+n)}
a('mapgo:0','exit')
check('地图返回','page===1&&tmp.mod===10')
a('nav:0','quick','lesson:1','hear','pick:1','submit','continue')
check('快练单项结束回首页','page===0')
a('nav:0','lesson:3','help','pick:0','submit','review','lesson:14','pick:2','submit')
check('语法辅助后独立换题','!S.err.includes(3)&&tmp.feedback.ok')
a('nav:6','reset','yes')
