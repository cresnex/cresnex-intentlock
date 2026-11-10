const modules=await Promise.all([import('./intentV2.test.mjs'),import('./v2SignedPackageState.test.mjs')]);
let passed=0;for(const m of modules)for(const {name,run}of m.cases){await run();passed++;console.log('PASS '+name);}console.log(JSON.stringify({passed,failed:0}));
