import { readFileSync, readdirSync, statSync } from 'node:fs'
import { dirname, join, relative, resolve, sep } from 'node:path'

const root = resolve(process.argv[2] ?? '.')
const registryPath = join(root, 'docs/LINKS.md')
const privatePrefixes = [
  'https://github.com/brik64/brik64',
  'https://github.com/brik64/skills',
  'https://github.com/brik64/brik64-logic',
  'https://github.com/brik64/silent-errors-ai-science',
]
const skipFetch = new Set(['https://x.com/brik64tech', 'https://ub.academia.edu/CarlosPerez'])
const engineOrigin = 'https://check.brik64.tech'
const urlPattern = /https:\/\/[A-Za-z0-9._~:/?#@!$&'*+,;=%-]+/g
const mailPattern = /mailto:[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+/g
const linkPattern = /\]\(([^)\s]+)\)/g
const extensions = new Set(['.md', '.yml', '.yaml', '.cff', '.ps1', '.sh', '.json', '.rb'])

function walk(dir) {
  const out = []
  for (const name of readdirSync(dir)) {
    if (dir === root && name === '.git') continue
    const path = join(dir, name)
    if (statSync(path).isDirectory()) out.push(...walk(path))
    else out.push(path)
  }
  return out
}

function extensionOf(path) {
  const base = path.slice(path.lastIndexOf('/') + 1)
  const dot = base.lastIndexOf('.')
  return dot === -1 ? '' : base.slice(dot)
}

function cellUrl(cell) {
  const linked = cell.match(/\]\(([^)\s]+)\)/)
  if (linked) return linked[1]
  const mail = cell.match(/mailto:[^\s)]+/)
  if (mail) return mail[0]
  const raw = cell.match(/https:\/\/[^\s)]+/)
  if (raw) return raw[0]
  return null
}

function loadRegistry(text) {
  const registry = new Map()
  const lines = text.split(/\r?\n/)
  let inTable = false
  for (const line of lines) {
    if (!line.trim().startsWith('|')) {
      inTable = false
      continue
    }
    const cells = line.split('|').slice(1, -1).map((cell) => cell.trim())
    if (cells.length < 4) continue
    if (cells[0] === 'Name' && cells[1] === 'Current URL' && cells[2] === 'Status') {
      inTable = true
      continue
    }
    if (!inTable) continue
    if (/^-+$/.test(cells[0].replace(/:/g, ''))) continue
    const url = cellUrl(cells[1])
    const status = cells[2]
    if (!url) throw new Error(`registry row has no URL: ${line}`)
    if (status !== 'REAL' && status !== 'TEMPORARY') {
      throw new Error(`registry status must be REAL or TEMPORARY: ${url}`)
    }
    if (registry.has(url)) throw new Error(`duplicate registry URL: ${url}`)
    if (status === 'TEMPORARY') {
      if (!url.includes('example.invalid') || !url.includes('TEMPORARY')) {
        throw new Error(`TEMPORARY URL is not an obvious placeholder: ${url}`)
      }
    } else if (url.includes('example.invalid')) {
      throw new Error(`REAL URL uses the placeholder host: ${url}`)
    }
    registry.set(url, status)
  }
  if (registry.size === 0) throw new Error('docs/LINKS.md has no registry rows')
  return registry
}

function slug(heading) {
  return heading
    .trim()
    .toLowerCase()
    .replace(/[`*_]/g, '')
    .replace(/[^\p{L}\p{N}\s-]/gu, '')
    .trim()
    .replace(/\s+/g, '-')
}

function headingsOutsideFences(text) {
  const found = []
  let fenced = false
  for (const line of text.split(/\r?\n/)) {
    if (line.startsWith('```')) {
      fenced = !fenced
      continue
    }
    if (fenced) continue
    const match = /^(#{1,6})\s+(.*)$/.exec(line)
    if (match) found.push(slug(match[2]))
  }
  return new Set(found)
}

function problemsForFile(path, registry) {
  const problems = []
  const text = readFileSync(path, 'utf8')
  const rel = relative(root, path).split(sep).join('/')
  const seen = new Set()

  function consider(raw) {
    const url = raw.replace(/[.,]$/, '')
    if (seen.has(url)) return
    seen.add(url)
    const status = registry.get(url)
    if (!status) {
      problems.push(`${rel}: URL is not in docs/LINKS.md: ${url}`)
      return
    }
    return { url, status }
  }

  for (const match of text.matchAll(urlPattern)) consider(match[0])
  for (const match of text.matchAll(mailPattern)) consider(match[0])

  const headings = headingsOutsideFences(text)
  for (const match of text.matchAll(linkPattern)) {
    const target = match[1]
    if (target.startsWith('http://') || target.startsWith('https://') || target.startsWith('mailto:')) {
      continue
    }
    const hashIndex = target.indexOf('#')
    const filePart = hashIndex === -1 ? target : target.slice(0, hashIndex)
    const hash = hashIndex === -1 ? '' : target.slice(hashIndex + 1)
    const filePath = filePart === '' ? path : resolve(dirname(path), filePart)
    const relFile = relative(root, filePath)
    if (relFile.startsWith('..') || relFile.includes(`..${sep}`)) {
      problems.push(`${rel}: link escapes the repository: ${target}`)
      continue
    }
    if (filePart !== '') {
      try {
        if (!statSync(filePath).isFile()) {
          problems.push(`${rel}: link is not a file: ${target}`)
          continue
        }
      } catch {
        problems.push(`${rel}: link is not a file: ${target}`)
        continue
      }
    }
    if (hash) {
      const body = filePath === path ? text : readFileSync(filePath, 'utf8')
      const slugs = filePath === path ? headings : headingsOutsideFences(body)
      if (!slugs.has(hash)) problems.push(`${rel}: missing heading #${hash} in ${target}`)
    }
  }
  return problems
}

function skipped(url) {
  if (url.startsWith('mailto:')) return true
  // Repository root links use a #readme fragment. Treat that as the same page as the root.
  if (privatePrefixes.some((p) => url === p || url.startsWith(`${p}/`) || url.startsWith(`${p}#`))) return true
  // X and Academia.edu answer 403 to automated runners. The profile URLs stay in the registry.
  return skipFetch.has(url)
}

async function fetchReal(url) {
  if (skipped(url)) return null
  // The hosted engine origin has no document at /. /health is the live probe.
  const target = url === engineOrigin ? `${engineOrigin}/health` : url
  const zenodo = /^https:\/\/doi\.org\/10\.5281\/zenodo\.(\d+)$/.exec(target)
  const response = await fetch(target, {
    // Verify the exact DOI registration without awaiting a third-party landing page.
    redirect: zenodo ? 'manual' : 'follow',
    signal: AbortSignal.timeout(20000),
    headers: { 'user-agent': 'brik64-link-check' },
  })
  await response.body?.cancel()
  if (zenodo && [301, 302, 303, 307, 308].includes(response.status)) {
    const destination = response.headers.get('location')
    const expected = new Set([
      `https://zenodo.org/doi/10.5281/zenodo.${zenodo[1]}`,
      `https://zenodo.org/records/${zenodo[1]}`,
      `https://zenodo.org/record/${zenodo[1]}`,
    ])
    if (expected.has(destination)) return null
    return `${target} did not resolve to its registered Zenodo record`
  }
  if (!response.ok) return `${target} returned ${response.status}`
  return null
}

const registry = loadRegistry(readFileSync(registryPath, 'utf8'))
const problems = []
for (const path of walk(root)) {
  if (!extensions.has(extensionOf(path))) continue
  problems.push(...problemsForFile(path, registry))
}

const realUrls = [...registry.entries()].filter(([, status]) => status === 'REAL').map(([url]) => url)
for (const url of realUrls) {
  try {
    const failure = await fetchReal(url)
    if (failure) problems.push(failure)
  } catch (error) {
    problems.push(`${url} ${error instanceof Error ? error.message : String(error)}`)
  }
}

if (problems.length > 0) {
  console.error('links FAIL')
  for (const problem of problems) console.error(problem)
  process.exit(1)
}

console.log('links OK')
console.log(`registry rows: ${registry.size}`)
