import { createHash } from 'node:crypto'
import { readFileSync, readdirSync, statSync } from 'node:fs'
import { dirname, join, relative, resolve, sep } from 'node:path'
import { fileURLToPath, pathToFileURL } from 'node:url'

const here = dirname(fileURLToPath(import.meta.url))
const bannerRel = 'brand/github-readme-banner.png'
const bannerSha256 = '5bfde16492adf7049aa1d199f7ed72f96519d043269acaf8dcd527a0c1c4b84a'
const patentLine = 'Apache-2.0 includes a patent grant.'
const skipContent = new Set(['scripts/leak-guard.mjs', 'scripts/banned-words.mjs'])

const word = (body) => new RegExp(`(?<![\\w-])${body}(?![\\w-])`, 'gi')

const banned = [
  { re: /\berror-free\b/gi, why: 'banned word' },
  { re: /\bbug-free\b/gi, why: 'banned word' },
  { re: /\bzero-bug\b/gi, why: 'banned word' },
  { re: /\bguarantee(s|d|ing)?\b/gi, why: 'banned word' },
  { re: /\bcertif(y|ies|ied|icate|icates|ication|ying)\b/gi, why: 'banned word' },
  { re: word('compliant'), why: 'banned word' },
  { re: /\baudit-passed\b/gi, why: 'banned word' },
  { re: /\bzero (bugs|faults|errors)\b/gi, why: 'banned word' },
  { re: word('preview'), why: 'banned word' },
  { re: word('available'), why: 'banned word' },
  { re: /\beliminat(e|es|ing) (all|ai model hallucinations)\b/gi, why: 'banned word' },
  { re: /\bpasses SOC 2\b/gi, why: 'banned word' },
  { re: /\bSOC\s*2\b/g, why: 'banned word' },
  { re: /\b12 papers\b/gi, why: 'banned word' },
]

const engineCodename = String.fromCharCode(66, 80, 49)

const leaks = [
  { re: /docs\/private/g, why: 'private path' },
  { re: /docs\\private/g, why: 'private path' },
  { re: /ip-protection-map/g, why: 'private path' },
  { re: new RegExp(`\\b${engineCodename}\\b`, 'g'), why: 'engine internal' },
  { re: word('bake'), why: 'engine internal' },
  { re: /\bBIR\b/g, why: 'BIR detail' },
  { re: /\bbir\b/g, why: 'BIR detail' },
  { re: /\.bir\b/g, why: 'BIR detail' },
  { re: /Phi\s*C/gi, why: 'engine internal' },
  { re: /Φ/g, why: 'engine internal' },
  { re: /\bTCE\b/g, why: 'engine internal' },
  { re: /\bCPF\b/g, why: 'engine internal' },
  { re: /hand parser/gi, why: 'engine internal' },
  { re: /target\s*[×x]\s*monomer/gi, why: 'engine internal' },
  { re: word('opcode'), why: 'engine internal' },
  { re: word('catalog'), why: 'engine internal' },
  { re: /\bprimitives?\b/gi, why: 'monomer internal' },
  { re: word('lowering'), why: 'engine internal' },
  { re: /\bemitters?\b/gi, why: 'engine internal' },
  { re: /\binterpreters?\b/gi, why: 'engine internal' },
  { re: /\boracles?\b/gi, why: 'engine internal' },
  { re: /\bproofs?\b/gi, why: 'engine internal' },
  { re: /\bHindley\b/g, why: 'engine internal' },
  { re: word('provisional'), why: 'pre-patent' },
  { re: word('patent'), why: 'pre-patent' },
  { re: /\bPCD-(Surface|Reference|Exchange)\b/g, why: 'PCD semantics' },
  { re: /PCD semantics/gi, why: 'PCD semantics' },
  { re: word('conformance'), why: 'PCD semantics' },
  { re: /\bexecutionPerformed\b/g, why: 'PCD semantics' },
  { re: /\btranslations?\b/gi, why: 'PCD semantics' },
  { re: /engine internals?/gi, why: 'engine internal' },
  { re: /\bengine source\b/gi, why: 'engine internal' },
  { re: /\bbackends?\b/gi, why: 'engine internal' },
  { re: /\bcrates?\b(?!\.io\b)/gi, why: 'engine internal' },
  { re: /\btrade[- ]secrets?\b/gi, why: 'pre-patent' },
  { re: /PCD-STD/g, why: 'private standard' },
  { re: /BRIK-STD/g, why: 'private standard' },
  // `.brik/` is the public project layout from `brik64 init` (CLI v0.1.2).
  { re: word('sealed'), why: 'pre-patent' },
]

const changelogBans = [
  { re: word('pricing'), why: 'changelog' },
  { re: word('price'), why: 'changelog' },
  { re: word('paid'), why: 'changelog' },
  { re: word('payments?'), why: 'changelog' },
  { re: word('plans?'), why: 'changelog' },
  { re: word('billing'), why: 'changelog' },
  { re: word('subscriptions?'), why: 'changelog' },
  { re: word('strategy'), why: 'changelog' },
  { re: word('internal'), why: 'changelog' },
]

const testCount = /\b\d[\d,]*\s+(?:[\w-]+\s+){0,4}(?:tests?|checks?|assertions?)\b/gi

const probes = [
  ['README.md', `${engineCodename} source stays out`, 'engine internal'],
  ['README.md', 'see docs/private/ip-protection-map.md', 'private path'],
  ['README.md', 'BIR header layout', 'BIR detail'],
  ['README.md', '12 tests passed', 'test count'],
  ['README.md', 'The result is guaranteed.', 'banned word'],
  ['README.md', 'error-free', 'banned word'],
  ['README.md', 'bug-free', 'banned word'],
  ['README.md', 'zero-bug', 'banned word'],
  ['README.md', 'certified', 'banned word'],
  ['README.md', 'certification', 'banned word'],
  ['README.md', 'certificate', 'banned word'],
  ['.github/workflows/sign-v019.yml', 'cosign verify-blob --certificate-identity "$IDENTITY"', null],
  ['.github/workflows/sign-v019.yml', '--certificate-identity certificate', 'banned word'],
  ['.github/workflows/sign-v019.yml', '--certificate-identity-extra', 'banned word'],
  ['README.md', '--certificate-identity', 'banned word'],
  ['README.md', 'compliant', 'banned word'],
  ['README.md', 'preview', 'banned word'],
  ['README.md', 'available', 'banned word'],
  ['README.md', 'planned', null],
  ['README.md', 'PCD-Reference conformance', 'PCD semantics'],
  ['README.md', 'hand parser notes', 'engine internal'],
  ['README.md', 'Phi C stays out', 'engine internal'],
  ['CHANGELOG.md', 'The paid plan is listed.', 'changelog'],
  ['LICENSE', 'A patent application number is 1.', 'pre-patent'],
  ['README.md', 'Software Logic Evidence Infrastructure', null],
  ['README.md', 'Digital Circuitality I: The Post-Debt Paradigm', null],
  ['README.md', 'Digital Circuitality IV: The EVA Algebra', null],
  ['README.md', '12 papers', 'banned word'],
  ['LICENSE', patentLine, null],
]

function walk(dir, root = dir) {
  const out = []
  for (const name of readdirSync(dir)) {
    if (dir === root && name === '.git') continue
    const path = join(dir, name)
    if (statSync(path).isDirectory()) out.push(...walk(path, root))
    else out.push(relative(root, path).split(sep).join('/'))
  }
  return out
}

function readAllowlist(dest) {
  const paths = []
  for (const raw of readFileSync(join(dest, 'scripts/allowlist.txt'), 'utf8').split('\n')) {
    const line = raw.trim()
    if (!line || line.startsWith('#')) continue
    if (line.includes('..') || line.startsWith('/') || line.includes('\\') || line.includes('docs/private')) {
      throw new Error(`allowlist rejected: ${line}`)
    }
    paths.push(line)
  }
  return paths
}

function typeProblem(rel) {
  if (rel === 'LICENSE' || rel === '.gitignore' || rel === '.editorconfig') return null
  if (rel === bannerRel) return null
  if (rel === 'packaging/homebrew/brik64.rb') return null
  if (/\.(md|json|ya?ml|txt|sh|ps1|cff)$/.test(rel)) return null
  if (rel.startsWith('scripts/') && rel.endsWith('.mjs')) return null
  return 'file type is not allowed'
}

function visibleText(rel, text) {
  if (rel !== 'LICENSE') return text
  return text.split(patentLine).join('')
}

export function scanFile(rel, text) {
  const findings = []
  if (rel.includes('docs/private') || rel.includes('docs\\private')) {
    findings.push({ rel, line: 0, word: rel, why: 'private path' })
  }
  const rules = banned.concat(leaks)
  if (rel === 'CHANGELOG.md' || rel.endsWith('/CHANGELOG.md')) rules.push(...changelogBans)
  const body = visibleText(rel, text)
  body.split('\n').forEach((line, index) => {
    for (const rule of rules) {
      rule.re.lastIndex = 0
      let match
      while ((match = rule.re.exec(line)) !== null) {
        // Only literal Cosign verification switches in the release workflow.
        if (rel === '.github/workflows/sign-v019.yml' && match[0] === 'certificate' &&
            match.index >= 2 && (match.index === 2 || /\s/.test(line[match.index - 3])) &&
            /^--certificate-(?:identity|oidc-issuer|github-workflow-sha)\s/.test(line.slice(match.index - 2))) continue
        findings.push({ rel, line: index + 1, word: match[0], why: rule.why })
      }
    }
    testCount.lastIndex = 0
    let match
    while ((match = testCount.exec(line)) !== null) {
      findings.push({ rel, line: index + 1, word: match[0], why: 'test count' })
    }
  })
  return findings
}

function checkPng(destFile, widthExpected, heightExpected, shaExpected, label) {
  const dest = readFileSync(destFile)
  const png = Buffer.from([137, 80, 78, 71, 13, 10, 26, 10])
  if (!dest.subarray(0, 8).equals(png)) return { error: `${label} is not a png` }
  const width = dest.readUInt32BE(16)
  const height = dest.readUInt32BE(20)
  if (width !== widthExpected || height !== heightExpected) {
    return { error: `${label} size ${width}x${height}` }
  }
  const sha256 = createHash('sha256').update(dest).digest('hex')
  if (sha256 !== shaExpected) return { error: `${label} bytes differ from the approved file` }
  return { width, height, sha256 }
}

export function contentFindings(dest) {
  const root = resolve(dest)
  const findings = []
  for (const rel of walk(root).sort()) {
    if (skipContent.has(rel) || rel === bannerRel) continue
    const buf = readFileSync(join(root, rel))
    if (buf.includes(0)) continue
    findings.push(...scanFile(rel, buf.toString('utf8')))
  }
  return findings
}

function runProbes() {
  let failed = 0
  for (const [rel, text, why] of probes) {
    const found = scanFile(rel, text)
    if (why === null) {
      if (found.length > 0) {
        console.error(`probe false positive: ${found.map((item) => item.why).join(', ')}`)
        failed += 1
      }
      continue
    }
    if (!found.some((item) => item.why === why)) {
      console.error(`probe missed: ${why}`)
      failed += 1
    }
  }
  if (failed > 0) process.exit(1)
  console.log('probes: caught every planted leak')
}

function runTree(dest) {
  const root = resolve(dest)
  const allowed = readAllowlist(root)
  const files = walk(root).sort()
  const findings = []
  const expected = [...allowed].sort()
  if (files.join('\n') !== expected.join('\n')) {
    findings.push({ rel: dest, line: 0, word: 'allowlist', why: 'tree does not match the allowlist' })
    const have = new Set(files)
    const want = new Set(expected)
    for (const rel of files) if (!want.has(rel)) console.error(`extra: ${rel}`)
    for (const rel of expected) if (!have.has(rel)) console.error(`missing: ${rel}`)
  }
  for (const rel of files) {
    if (rel === bannerRel) {
      const image = checkPng(join(root, rel), 1500, 500, bannerSha256, 'banner')
      if (image.error) findings.push({ rel, line: 0, word: rel, why: image.error })
      continue
    }
    if (skipContent.has(rel)) continue
    const typeError = typeProblem(rel)
    if (typeError) {
      findings.push({ rel, line: 0, word: rel, why: typeError })
      continue
    }
    const text = readFileSync(join(root, rel), 'utf8')
    if (text.includes('\0')) findings.push({ rel, line: 0, word: 'nul', why: 'binary text' })
    findings.push(...scanFile(rel, text))
    if (rel === 'LICENSE') {
      for (const sentence of [
        '<!-- DRAFT - pending Comandante legal review -->',
        'BRIK64 Commercial License',
        'BRIK64 Inc. (Delaware). All rights reserved.',
        'without a written commercial agreement',
        'Documentation in this repository is viewable only.',
        'Trademarks, including BRIK64, are reserved.',
        'without warranty of any kind',
        'https://brik64.tech',
      ]) {
        if (!text.includes(sentence)) {
          findings.push({ rel, line: 0, word: 'LICENSE', why: 'license placeholder is incomplete' })
        }
      }
    }
  }
  if (findings.length > 0) {
    console.error('guard FAIL')
    for (const item of findings) console.error(`${item.rel}:${item.line}  ${item.why}`)
    process.exit(1)
  }
  const banner = checkPng(join(root, bannerRel), 1500, 500, bannerSha256, 'banner')
  console.log('guard OK')
  console.log(`tree files: ${files.length}`)
  console.log(`banner: ${banner.width}x${banner.height} ${banner.sha256}`)
}

function isDirectRun() {
  const entry = process.argv[1]
  if (!entry) return false
  return pathToFileURL(resolve(entry)).href === import.meta.url
}

if (isDirectRun()) {
  const args = process.argv.slice(2)
  if (args.includes('--probes')) runProbes()
  else if (args.length === 1) runTree(args[0])
  else {
    console.error(`usage: node ${relative(resolve(here, '..'), fileURLToPath(import.meta.url))} <tree> | --probes`)
    process.exit(1)
  }
}
