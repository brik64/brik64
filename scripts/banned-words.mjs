import { contentFindings } from './leak-guard.mjs'

const dest = process.argv[2] ?? '.'
const findings = contentFindings(dest).filter((item) => item.why === 'banned word')

if (findings.length > 0) {
  console.error('banned-word check FAIL')
  for (const item of findings) console.error(`${item.rel}:${item.line}  ${item.why}`)
  process.exit(1)
}

console.log('banned-word check OK')
