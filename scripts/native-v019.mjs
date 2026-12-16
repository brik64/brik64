import assert from 'node:assert/strict'
import {createHash} from 'node:crypto'
import {execFile} from 'node:child_process'
import {promisify} from 'node:util'
import {createServer} from 'node:http'
import {readFileSync, mkdtempSync, mkdirSync, existsSync, readdirSync, writeFileSync, rmSync} from 'node:fs'
import {join, resolve} from 'node:path'
import {tmpdir} from 'node:os'

const win = process.platform === 'win32'
const target = (win ? 'windows' : process.platform) + '-' + process.arch
assert.equal(target, process.env.TARGET)
const filename = 'brik64-cli-v0.1.9-' + target + (win ? '.zip' : '.tar.gz')
const sha = bytes => createHash('sha256').update(bytes).digest('hex')
const manifest = readFileSync('stage/SHA256SUMS.txt')
assert.equal(sha(manifest), '15d886451c6efd2bdbda9acd6ed0e686d814ea5fbbaceea8ea09109c83227bc5')
const archive = readFileSync(join('stage',filename))
assert.ok(manifest.toString().split('\n').includes(sha(archive)+'  '+filename))
const files = new Map([['/v0.1.9/'+filename,archive],['/v0.1.9/SHA256SUMS.txt',manifest]])
const server = createServer((req,res)=>{
  const data = files.get(req.url)
  res.writeHead(data ? 200 : 404)
  res.end(data)
})
const home = mkdtempSync(join(tmpdir(),'brik64-install-'))
const prefix = join(home,'brik64')
const command = win ? join(prefix,'brik64.cmd') : join(home,'bin','brik64')
const env = {...process.env,HOME:home,USERPROFILE:home,LOCALAPPDATA:home,BRIK64_PREFIX:prefix,
  BRIK64_BIN_DIR:join(home,'bin'),BRIK64_NO_UPDATE:'1'}
const project = join(home,'project')
mkdirSync(project)
writeFileSync(join(project,'sample.py'),'def add(x,y): return x+y\n')
const exec = promisify(execFile)
const cli = (...args) => win
  ? exec('cmd.exe',['/d','/s','/c','""'+command+'" '+args.join(' ')+'"'],{cwd:project,env,windowsVerbatimArguments:true})
  : exec(command,args,{cwd:project,env})
try {
  await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve))
  for (const [step,version] of ['0.1.9','0.1.8','0.1.9'].entries()) {
    const installEnv = {...env,BRIK64_VERSION:version}
    if(version==='0.1.9') installEnv.BRIK64_BASE_URL = 'http://127.0.0.1:'+server.address().port
    const args = win ? ['-NoProfile','-File',resolve('install/install.ps1')] : [resolve('install/install.sh')]
    await exec(win?'pwsh':'bash',args,{cwd:home,env:installEnv})
    const meta = JSON.parse((await cli('version','--json')).stdout)
    assert.equal(meta.version,version)
    assert.equal(meta.engine.builtin_key,'public-v'+version.replaceAll('.',''))
    assert.ok(existsSync(join(prefix,'v'+version,'README.md')))
    if(version==='0.1.9'){
      const out = 'report'+step
      await cli('blueprint','.','--out',out,'--json')
      const names = readdirSync(join(project,out),{recursive:true})
      for(const f of ['BLUEPRINT-TECHNICAL.md','blueprint-report.json','technical-project-map.mmd']) assert.ok(names.includes(f),f)
      assert.ok(!names.some(n=>/\.pdf$/i.test(n)))
    }
    console.log(target,step,version,'OK')
  }
  assert.ok(existsSync(join(prefix,'v0.1.8','README.md')))
} finally {
  server.close()
  rmSync(home,{recursive:true,force:true})
}
