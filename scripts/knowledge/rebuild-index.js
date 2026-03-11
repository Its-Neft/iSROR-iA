import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const repoRoot = path.resolve(__dirname, '..', '..');
const knowledgeRoot = path.join(repoRoot, 'knowledge');
const outputPath = path.join(knowledgeRoot, '00_INDEX.md');

const sectionOrder = [
  'systems',
  'vanguard',
  'database',
  'events',
  'security',
  'operations',
  'decisions',
  'sessions',
  'templates',
];

function titleCase(value) {
  return value
    .replace(/[-_]+/g, ' ')
    .replace(/\b\w/g, (match) => match.toUpperCase());
}

function listMarkdownFiles(dirPath) {
  if (!fs.existsSync(dirPath)) {
    return [];
  }

  return fs
    .readdirSync(dirPath, { withFileTypes: true })
    .filter((entry) => entry.isFile() && entry.name.toLowerCase().endsWith('.md'))
    .map((entry) => entry.name)
    .sort((a, b) => a.localeCompare(b));
}

const lines = [
  '# iSROR-iA Knowledge Index',
  '',
  'Curated knowledge base for Silkroad Online private server work.',
  '',
  '## Rules',
  '',
  '- Keep stable knowledge in canonical files.',
  '- Keep temporary discoveries in `sessions/`.',
  '- Do not commit secrets, passwords or volatile sensitive values.',
  '- After important changes, run `node scripts/knowledge/rebuild-index.js`.',
  '',
];

for (const section of sectionOrder) {
  const sectionPath = path.join(knowledgeRoot, section);
  const files = listMarkdownFiles(sectionPath);

  lines.push(`## ${titleCase(section)}`);
  lines.push('');

  if (files.length === 0) {
    lines.push('- Empty');
    lines.push('');
    continue;
  }

  for (const fileName of files) {
    lines.push(`- [${fileName}](${section}/${fileName})`);
  }

  lines.push('');
}

fs.writeFileSync(outputPath, `${lines.join('\n')}\n`, 'utf8');
console.log(`UPDATED ${outputPath}`);
