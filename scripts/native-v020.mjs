import assert from 'node:assert/strict'
import {createHash} from 'node:crypto'
import {execFile} from 'node:child_process'
import {promisify} from 'node:util'
import {createServer} from 'node:http'
import {readFileSync, mkdtempSync, mkdirSync, existsSync, readdirSync, writeFileSync, rmSync} from 'node:fs'
import {join, resolve} from 'node:path'
import {tmpdir} from 'node:os'

const target = `${process.platform === 'win32' ? 'windows' : process.platform}-${process.arch}`
assert.equal(target, process.env.TARGET, `TARGET must be ${target}`)
const win = process.platform === 'win32'
const filename = `brik64-cli-v0.2.0-${target}${win ? '.zip' : '.tar.gz'}`
const sha = bytes => createHash('sha256').update(bytes).digest('hex')
const manifest = readFileSync('stage/SHA256SUMS.txt')
assert.equal(sha(manifest), process.env.V020_MANIFEST_SHA256)
const archive = readFileSync(join('stage', filename))
assert.ok(manifest.toString().split('\n').includes(`${sha(archive)}  ${filename}`))

const prior = filename.replace('v0.2.0', 'v0.1.9')
const priorManifest = readFileSync('prior/SHA256SUMS.txt')
const priorArchive = readFileSync(join('prior', prior))
assert.ok(priorManifest.toString().split('\n').includes(`${sha(priorArchive)}  ${prior}`))
const files = new Map([
  [`/v0.2.0/${filename}`, archive],
  ['/v0.2.0/SHA256SUMS.txt', manifest],
  [`/v0.1.9/${prior}`, priorArchive],
  ['/v0.1.9/SHA256SUMS.txt', priorManifest]
])
const server = createServer((req, res) => {
  const data = files.get(req.url)
  res.writeHead(data ? 200 : 404)
  res.end(data)
})
const exec = promisify(execFile)
const home = mkdtempSync(join(tmpdir(), 'brik64-native-v020-'))
const prefix = join(home, 'brik64')
const command = win ? join(prefix, 'brik64.cmd') : join(home, 'bin', 'brik64')
const env = {
  ...process.env,
  HOME: home,
  USERPROFILE: home,
  LOCALAPPDATA: home,
  TEMP: home,
  TMP: home,
  BRIK64_PREFIX: prefix,
  BRIK64_BIN_DIR: join(home, 'bin'),
  BRIK64_NO_UPDATE: '1',
  BRIK64_TELEMETRY: '0'
}
const project = join(home, 'project')
mkdirSync(project)
writeFileSync(join(project, 'sample.py'), 'def add(x, y): return x + y\n')
const cli = (...args) => win
  ? exec('cmd.exe', ['/d', '/s', '/c', `""${command}" ${args.join(' ')}"`], {cwd: project, env, windowsVerbatimArguments: true})
  : exec(command, args, {cwd: project, env})

try {
  await new Promise(done => server.listen(0, '127.0.0.1', done))
  for (const [step, version] of ['0.2.0', '0.1.9', '0.2.0'].entries()) {
    const installEnv = {...env, BRIK64_VERSION: version, BRIK64_BASE_URL: `http://127.0.0.1:${server.address().port}`}
    const installer = win ? ['-NoProfile', '-File', resolve('install/install.ps1')] : [resolve('install/install.sh')]
    await exec(win ? 'pwsh' : 'bash', installer, {cwd: home, env: installEnv})
    const meta = JSON.parse((await cli('version', '--json')).stdout)
    assert.equal(meta.version, version)
    assert.equal(meta.engine.builtin_key, `public-v${version.replaceAll('.', '')}`)
    assert.ok(existsSync(join(prefix, `v${version}`, 'README.md')))
    if (version === '0.2.0') {
      const out = `report${step}`
      await cli('blueprint', '.', '--out', out, '--json')
      const names = readdirSync(join(project, out), {recursive: true})
      for (const required of ['BLUEPRINT-TECHNICAL.md', 'blueprint-report.json', 'technical-project-map.mmd']) assert.ok(names.includes(required), required)
      assert.ok(!names.some(name => /\.pdf$/i.test(name)))
    }
    console.log(`${target} step=${step} version=${version} OK`)
  }
  assert.ok(existsSync(join(prefix, 'v0.1.9', 'README.md')))
} finally {
  server.close()
  rmSync(home, {recursive: true, force: true})
}
