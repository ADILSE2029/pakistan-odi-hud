'use strict';
const path=require('path');
const p=require('../extracover-sdk-0.4.0-beta.1-windows/extracover-sdk-0.4.0-beta.1/lib/preview.js');
const browser=p.findBrowser();if(!browser)throw Error('No browser');
for(const [w,h] of [[1440,900],[1920,1080]]){
 const out=path.join(__dirname,'preview',`build-layout-${w}x${h}.png`);
 const result=p.screenshot(browser,path.join(__dirname,'preview/build-layout.html'),out,{w,h});
 if(!result.ok)throw Error(result.error);console.log(out);
}
