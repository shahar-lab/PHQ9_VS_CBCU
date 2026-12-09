// Copies the figures the deck shows from the analysis job-folders into public/figures/.
// Runs before every dev/build/export, so the slides always show the latest run.
import { copyFileSync, existsSync, mkdirSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

const here         = dirname(fileURLToPath(import.meta.url))
const project_root = join(here, '..')
const out_dir      = join(here, 'public', 'figures')

const figures = [
  'analysis/sigma_joint_icc/output/04_icc_posteriors.png',
  'analysis/sigma_joint_icc/output/10_population_and_individual_u.png',
  'analysis/sigma_joint_icc/output/14_clinical_report_v3_recommended.png',
]

mkdirSync(out_dir, { recursive: true })
for (const rel of figures) {
  const src = join(project_root, rel)
  if (!existsSync(src)) { console.warn(`missing figure: ${rel}`); continue }
  copyFileSync(src, join(out_dir, rel.split('/').pop()))
}
console.log(`figures synced to public/figures/ (${figures.length})`)
