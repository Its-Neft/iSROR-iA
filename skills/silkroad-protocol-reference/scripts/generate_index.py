#!/usr/bin/env python3
"""
Silkroad Packet Index Generator
Creates a comprehensive index of all packets and their documentation
"""

import os
import json
import re
from pathlib import Path
from typing import Dict, List, Set
import argparse


class PacketIndexer:
    def __init__(self, wiki_path: str):
        self.wiki_path = Path(wiki_path)
        self.packets = {}
        self.categories = {}
        self.errors = set()
        self.systems = set()

    def analyze_wiki(self):
        """Analyze the entire wiki and extract packet information"""
        if not self.wiki_path.exists():
            print(f"Wiki path not found: {self.wiki_path}")
            return

        for md_file in self.wiki_path.glob("*.md"):
            if md_file.name.startswith('.') or md_file.name in ['_Footer.md', '_Sidebar.md']:
                continue

            try:
                with open(md_file, 'r', encoding='utf-8') as f:
                    content = f.read()
                    self.analyze_document(md_file.name, content)
            except Exception as e:
                print(f"Error analyzing {md_file.name}: {e}")

    def analyze_document(self, filename: str, content: str):
        """Analyze a single document for packet information"""
        # Extract opcodes
        opcodes = re.findall(r'0x[0-9A-Fa-f]{4}', content)

        # Categorize by filename/prefix
        category = self.categorize_document(filename)

        # Extract packet names and descriptions
        packet_info = self.extract_packet_info(content)

        # Store packet information
        for opcode in opcodes:
            opcode_upper = opcode.upper()
            if opcode_upper not in self.packets:
                self.packets[opcode_upper] = {
                    'opcode': opcode_upper,
                    'documents': [],
                    'categories': set(),
                    'description': '',
                    'packet_names': []
                }

            self.packets[opcode_upper]['documents'].append(filename)
            self.packets[opcode_upper]['categories'].add(category)

            # Add packet names found in this document
            if packet_info:
                self.packets[opcode_upper]['packet_names'].extend(
                    packet_info.get('names', []))
                if not self.packets[opcode_upper]['description'] and packet_info.get('description'):
                    self.packets[opcode_upper]['description'] = packet_info['description']

        # Extract error codes
        error_codes = re.findall(r'[A-Z_]+_ERROR(?:_[A-Z_]+)*', content)
        self.errors.update(error_codes)

        # Extract system names
        systems = re.findall(
            r'(?:AGENT|GATEWAY|DOWNLOAD|FRAMEWORK)_[A-Z_]+', content)
        self.systems.update(systems)

    def categorize_document(self, filename: str) -> str:
        """Categorize document by filename"""
        filename_lower = filename.lower()

        if 'agent' in filename_lower:
            return 'Agent'
        elif 'gateway' in filename_lower:
            return 'Gateway'
        elif 'download' in filename_lower:
            return 'Download'
        elif 'framework' in filename_lower:
            return 'Framework'
        elif 'global' in filename_lower:
            return 'Global'
        elif 'auth' in filename_lower or 'login' in filename_lower:
            return 'Authentication'
        elif 'party' in filename_lower:
            return 'Party'
        elif 'guild' in filename_lower:
            return 'Guild'
        elif 'stall' in filename_lower or 'consignment' in filename_lower:
            return 'Economy'
        elif 'exchange' in filename_lower:
            return 'Trading'
        elif 'inventory' in filename_lower or 'equipment' in filename_lower:
            return 'Inventory'
        elif 'skill' in filename_lower or 'combat' in filename_lower:
            return 'Combat'
        elif 'entity' in filename_lower or 'movement' in filename_lower:
            return 'Movement'
        elif 'chat' in filename_lower:
            return 'Communication'
        else:
            return 'Other'

    def extract_packet_info(self, content: str) -> Dict:
        """Extract packet information from content"""
        info = {
            'names': [],
            'description': ''
        }

        # Extract packet names (usually in headers or defined)
        lines = content.split('\n')
        for line in lines[:20]:  # Check first 20 lines
            if '#' in line and ('PACKET' in line.upper() or 'MESSAGE' in line.upper()):
                # Extract name from header
                name_match = re.search(r'#+\s*(.+?)(?:\s*\(|\s*$)', line)
                if name_match:
                    info['names'].append(name_match.group(1).strip())

        # Extract description (first paragraph after header)
        paragraphs = re.split(r'\n\s*\n', content)
        if len(paragraphs) > 1:
            description = paragraphs[1].strip()
            if len(description) < 500:  # Reasonable description length
                info['description'] = description

        return info

    def generate_index(self) -> Dict:
        """Generate comprehensive index"""
        # Convert sets to lists for JSON serialization
        packets_clean = {}
        for opcode, data in self.packets.items():
            packets_clean[opcode] = {
                'opcode': data['opcode'],
                'documents': data['documents'],
                'categories': list(data['categories']),
                'description': data['description'],
                'packet_names': list(set(data['packet_names']))
            }

        # Group by categories
        categories = {}
        for packet_data in packets_clean.values():
            for category in packet_data['categories']:
                if category not in categories:
                    categories[category] = []
                categories[category].append(packet_data['opcode'])

        return {
            'packets': packets_clean,
            'categories': categories,
            'errors': sorted(list(self.errors)),
            'systems': sorted(list(self.systems)),
            'total_packets': len(packets_clean),
            'total_documents': len(set(doc for p in packets_clean.values() for doc in p['documents']))
        }

    def save_index(self, output_path: str):
        """Save the generated index to JSON file"""
        index = self.generate_index()

        with open(output_path, 'w', encoding='utf-8') as f:
            json.dump(index, f, indent=2, ensure_ascii=False)

        print(f"Index saved to {output_path}")
        print(f"Total packets documented: {index['total_packets']}")
        print(f"Categories: {', '.join(index['categories'].keys())}")


def main():
    parser = argparse.ArgumentParser(
        description='Silkroad Packet Index Generator')
    parser.add_argument('--wiki-path', default='../SilkroadDoc.wiki',
                        help='Path to Silkroad wiki directory')
    parser.add_argument('--output', default='packet_index.json',
                        help='Output JSON file path')

    args = parser.parse_args()

    # Adjust wiki path relative to script location
    script_dir = Path(__file__).parent
    wiki_path = script_dir / "../../../../../SilkroadDoc.wiki"

    # If relative path doesn't work, try absolute path
    if not wiki_path.exists():
        wiki_path = Path("E:/ISROR_Tools/SilkroadDoc.wiki")

    indexer = PacketIndexer(str(wiki_path))
    indexer.analyze_wiki()

    output_path = script_dir / args.output
    indexer.save_index(str(output_path))


if __name__ == '__main__':
    main()
