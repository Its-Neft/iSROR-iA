import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const repoRoot = path.resolve(__dirname, '..', '..');
const knowledgeRoot = path.join(repoRoot, 'knowledge');

function slugify(value) {
  return String(value || '')
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '')
    .replace(/-{2,}/g, '-');
}

function ensureDir(dirPath) {
  fs.mkdirSync(dirPath, { recursive: true });
}

function writeIfMissing(filePath, contents) {
  ensureDir(path.dirname(filePath));

  if (fs.existsSync(filePath)) {
    console.log(`EXISTS ${filePath}`);
    return;
  }

  fs.writeFileSync(filePath, contents, 'utf8');
  console.log(`CREATED ${filePath}`);
}

function buildSessionTemplate(title) {
  const today = new Date().toISOString().slice(0, 10);

  return `# ${title}

## Date

${today}

## Request

Describe the user request or working context.

## What We Found

- Fact 1
- Fact 2

## What Changed

- File or DB object
- File or DB object

## Stable Learnings

- What should be promoted to canonical knowledge later

## Follow-up

- Next action
`;
}

function buildDecisionTemplate(title) {
  return `# ${title}

## Status

Accepted

## Context

What problem are we solving?

## Decision

What was decided?

## Consequences

- Benefit
- Tradeoff

## References

- Related file or doc
`;
}

function buildSystemTemplate(title) {
  return `# ${title}

## Purpose

Short description of the system.

## Core Objects

- Table / procedure / service
- Table / procedure / service

## Operational Notes

- Important behavior
- Important limitation

## Files

- Related file path

## Last Updated

${new Date().toISOString().slice(0, 10)}
`;
}

const [, , type, ...titleParts] = process.argv;
const title = titleParts.join(' ').trim();

if (!type || !title) {
  console.log('Usage: node scripts/knowledge/new-entry.js <session|decision|system> "<title>"');
  process.exit(1);
}

const normalizedType = String(type).toLowerCase();
const safeTitle = title.trim();
const slug = slugify(safeTitle);

if (!slug) {
  console.log('Title produced an empty slug.');
  process.exit(1);
}

if (normalizedType === 'session') {
  const fileName = `${new Date().toISOString().slice(0, 10)}-${slug}.md`;
  const filePath = path.join(knowledgeRoot, 'sessions', fileName);
  writeIfMissing(filePath, buildSessionTemplate(safeTitle));
} else if (normalizedType === 'decision') {
  const filePath = path.join(knowledgeRoot, 'decisions', `${slug}.md`);
  writeIfMissing(filePath, buildDecisionTemplate(safeTitle));
} else if (normalizedType === 'system') {
  const filePath = path.join(knowledgeRoot, 'systems', `${slug}.md`);
  writeIfMissing(filePath, buildSystemTemplate(safeTitle));
} else {
  console.log('Unknown type. Use session, decision, or system.');
  process.exit(1);
}
