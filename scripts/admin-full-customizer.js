(()=> {
'use strict';
const catalog=[
 {key:'main.nav',label:'شريط التنقل الرئيسي',selector:'.mithaq-bottom-nav',kind:'container'},
 {key:'home.hero',label:'بطاقة الرئيسية',selector:'.member-hero-card',kind:'card'},
 {key:'home.services',label:'أدوات الرئيسية',selector:'.member-service',kind:'repeated'},
 {key:'profile.cover',label:'غلاف الملف الشخصي',selector:'.member-profile-cover',kind:'card'},
 {key:'profile.cards',label:'بطاقات الملف الشخصي',selector:'.member-profile-card',kind:'repeated'},
 {key:'members.filters',label:'فلاتر الأعضاء',selector:'#members .card',kind:'card'},
 {key:'messages.compose',label:'شريط كتابة الرسائل',selector:'.mithaq-chat-compose',kind:'container'},
 {key:'messages.bubble',label:'فقاعات الرسائل',selector:'.mithaq-chat-bubble',kind:'repeated'},
 {key:'admin.card',label:'بطاقات لوحة الإدارة',selector:'.mithaq-admin-card',kind:'repeated'},
 {key:'forms.fields',label:'حقول النماذج',selector:'.field input,.field select,.field textarea',kind:'repeated'}
];
const defaults={color:'',background:'',fontSize:'',width:'',height:'',radius:'',borderColor:'',moveX:0,moveY:0,visible:true,label:''};
let settings={};
let selected=catalog[0].key;
let root=null;
const safeColor=v=>/^#[0-9a-f]{3,8}$/i.test(v)||/^rgba?\([0-9.,%\s]+\)$/i.test(v)||/^transparent$/i.test(v);
const cssSize=v=>/^\d{1,4}(px|rem|%)$/.test(v);
function targets(item){try{return [...document.querySelectorAll(item.selector)];}catch(_){return [];}}
function apply(item,value){
 const cfg={...defaults,...(value||{})};
 targets(item).forEach(el=>{
  el.style.color=safeColor(cfg.color)?cfg.color:'';
  el.style.backgroundColor=safeColor(cfg.background)?cfg.background:'';
  el.style.fontSize=cssSize(cfg.fontSize)?cfg.fontSize:'';
  el.style.width=cssSize(cfg.width)?cfg.width:'';
  el.style.height=cssSize(cfg.height)?cfg.height:'';
  el.style.borderRadius=cssSize(cfg.radius)?cfg.radius:'';
  el.style.borderColor=safeColor(cfg.borderColor)?cfg.borderColor:'';
  el.style.transform=(Number(cfg.moveX)||Number(cfg.moveY))?'translate('+Math.max(-200,Math.min(200,Number(cfg.moveX)||0))+'px,'+Math.max(-200,Math.min(200,Number(cfg.moveY)||0))+'px)':'';
  if(cfg.visible===false)el.hidden=true;else if(el.dataset.mithaqAdminHidden==='1'){el.hidden=false;delete el.dataset.mithaqAdminHidden;}
  if(cfg.visible===false)el.dataset.mithaqAdminHidden='1';
 });
}
function applyAll(){catalog.forEach(item=>apply(item,settings[item.key]));}
function el(tag,attrs={},text=''){const node=document.createElement(tag);Object.entries(attrs).forEach(([k,v])=>{if(k==='class')node.className=v;else node.setAttribute(k,v);});if(text)node.textContent=text;return node;}
function build(){
 const panel=el('section',{class:'card mithaq-admin-card',id:'mithaqFullCustomizer',dir:'rtl'});
 panel.innerHTML='<div class="mithaq-admin-heading"><div><span class="member-eyebrow">MITHAQ • DESIGN CONTROL</span><h2>محرر تصميم وتحكم التطبيق</h2><p class="muted">تحكم في الألوان والمقاسات والمواقع والظهور لكل مجموعة من عناصر ميثاق، مع معاينة قبل الحفظ.</p></div><span class="mithaq-admin-shield">🎨</span></div><div class="field"><label for="mithaqDesignTarget">اختر العنصر أو الأداة</label><select id="mithaqDesignTarget"></select></div><div class="mithaq-customizer-grid"><div class="field"><label>لون النص</label><input id="mcColor" type="text" placeholder="#333333"></div><div class="field"><label>لون الخلفية</label><input id="mcBg" type="text" placeholder="#ffffff"></div><div class="field"><label>حجم الخط</label><input id="mcFont" placeholder="16px"></div><div class="field"><label>العرض</label><input id="mcWidth" placeholder="100% أو 320px"></div><div class="field"><label>الارتفاع</label><input id="mcHeight" placeholder="60px"></div><div class="field"><label>استدارة الحواف</label><input id="mcRadius" placeholder="14px"></div><div class="field"><label>لون الإطار</label><input id="mcBorder" placeholder="#eeeeee"></div><div class="field"><label>تحريك أفقي (px)</label><input id="mcX" type="number" min="-200" max="200" value="0"></div><div class="field"><label>تحريك عمودي (px)</label><input id="mcY" type="number" min="-200" max="200" value="0"></div><div class="field"><label>الظهور</label><select id="mcVisible"><option value="true">ظاهر</option><option value="false">مخفي</option></select></div><div class="field"><label>اسم إداري للعنصر</label><input id="mcLabel" placeholder="اسم توضيحي داخل المحرر"></div></div><div class="row"><button type="button" class="secondary" id="mcPreview">معاينة التعديل</button><button type="button" class="primary" id="mcSave">حفظ ونشر الإعداد</button><button type="button" class="secondary" id="mcReset">استعادة الافتراضي</button></div><p id="mcStatus" class="notice" aria-live="polite"></p><p class="notice">التغييرات تحفظ في قاعدة البيانات وتطبق على العناصر المحددة. إعدادات الصلاحيات والعمليات الحساسة تبقى محمية ولا تُعطّل من محرر الشكل.</p>';
 const style=el('style');style.textContent='#mithaqFullCustomizer .mithaq-customizer-grid{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:0 12px}#mithaqFullCustomizer .mithaq-customizer-grid input{direction:ltr;text-align:left}@media(min-width:700px){#mithaqFullCustomizer .mithaq-customizer-grid{grid-template-columns:repeat(3,minmax(0,1fr))}}';panel.prepend(style);
 const host=document.getElementById('admin');const first=host?.querySelector('.mithaq-admin-card');if(first&&!document.getElementById('mithaqFullCustomizer'))first.after(panel);
 const select=panel.querySelector('#mithaqDesignTarget');
 catalog.forEach(item=>select.append(new Option(item.label,item.key)));
 const fields={color:'mcColor',background:'mcBg',fontSize:'mcFont',width:'mcWidth',height:'mcHeight',radius:'mcRadius',borderColor:'mcBorder',moveX:'mcX',moveY:'mcY',visible:'mcVisible',label:'mcLabel'};
 function readForm(){const out={};Object.entries(fields).forEach(([k,id])=>{const v=panel.querySelector('#'+id).value;out[k]=['moveX','moveY'].includes(k)?Number(v)||0:k==='visible'?v==='true':v.trim();});return out;}
 function fill(){const cfg={...defaults,...(settings[selected]||{})};Object.entries(fields).forEach(([k,id])=>panel.querySelector('#'+id).value=String(cfg[k]??defaults[k]));}
 select.addEventListener('change',()=>{selected=select.value;fill();});
 panel.querySelector('#mcPreview').addEventListener('click',()=>{settings[selected]=readForm();apply(catalog.find(x=>x.key===selected),settings[selected]);panel.querySelector('#mcStatus').textContent='تم تطبيق المعاينة على هذه الصفحة فقط؛ احفظ لنشرها.';});
 panel.querySelector('#mcSave').addEventListener('click',async()=>{
  const status=panel.querySelector('#mcStatus');const button=panel.querySelector('#mcSave');
  if(!window.supabaseClient){status.textContent='تعذر الاتصال بقاعدة البيانات.';return;}
  if(!window.isMithaqPrimaryAdmin){status.textContent='الحفظ متاح للمدير الرئيسي فقط.';return;}
  button.disabled=true;status.textContent='جارٍ حفظ الإعداد...';
  const value=readForm();const {data,error}=await window.supabaseClient.rpc('mithaq_admin_save_ui_setting',{p_key:selected,p_value:value});
  button.disabled=false;if(error){status.textContent='تعذر الحفظ: '+error.message;return;}
  settings[selected]=value;apply(catalog.find(x=>x.key===selected),value);status.textContent='تم حفظ الإعداد في قاعدة البيانات. وقت الحفظ: '+new Date(data).toLocaleString('ar');
 });
 panel.querySelector('#mcReset').addEventListener('click',async()=>{
  const status=panel.querySelector('#mcStatus');const button=panel.querySelector('#mcSave');
  const value={...defaults};panel.querySelector('#mcColor').value='';panel.querySelector('#mcBg').value='';panel.querySelector('#mcFont').value='';panel.querySelector('#mcWidth').value='';panel.querySelector('#mcHeight').value='';panel.querySelector('#mcRadius').value='';panel.querySelector('#mcBorder').value='';panel.querySelector('#mcX').value='0';panel.querySelector('#mcY').value='0';panel.querySelector('#mcVisible').value='true';panel.querySelector('#mcLabel').value='';
  settings[selected]=value;apply(catalog.find(x=>x.key===selected),value);
  const {error}=await window.supabaseClient.rpc('mithaq_admin_save_ui_setting',{p_key:selected,p_value:value});
  status.textContent=error?'تعذر استعادة الافتراضي: '+error.message:'تمت استعادة الإعداد الافتراضي وحفظه.';
 });
 fill();
}
async function load(){
 if(!document.getElementById('mithaqFullCustomizer'))build();
 const status=document.getElementById('mcStatus');
 if(!window.supabaseClient||!window.isMithaqPrimaryAdmin){if(status)status.textContent='المحرر متاح للمدير الرئيسي فقط.';return;}
 const {data,error}=await window.supabaseClient.rpc('mithaq_admin_list_ui_settings');
 if(error){if(status)status.textContent='تعذر تحميل الإعدادات: '+error.message;return;}
 settings={};(data||[]).forEach(row=>settings[row.setting_key]=row.setting_value||{});
 applyAll();
 const select=document.getElementById('mithaqDesignTarget');if(select){selected=select.value||catalog[0].key;const event=new Event('change');select.dispatchEvent(event);}
}
function watch(){
 const admin=document.getElementById('admin');if(!admin)return;
 const observer=new MutationObserver(()=>{if(!admin.classList.contains('hidden'))load().catch(e=>console.error('MITHAQ customizer:',e));});
 observer.observe(admin,{attributes:true,attributeFilter:['class']});
 if(!admin.classList.contains('hidden'))load().catch(e=>console.error(e));
}
if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',watch,{once:true});else watch();
})();