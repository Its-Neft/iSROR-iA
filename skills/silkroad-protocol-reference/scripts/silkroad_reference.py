#!/usr/bin/env python3
"""
Silkroad Protocol Reference Tool
Search and query Silkroad Online protocol documentation
"""

import os
import json
import re
from pathlib import Path
from typing import Dict, List, Optional
import argparse


class SilkroadProtocolReference:
    def __init__(self, wiki_path: str):
        self.wiki_path = Path(wiki_path)
        self.documents = {}
        self.index = {}
        self.load_documents()

    def load_documents(self):
        """Load all markdown documents from the wiki"""
        if not self.wiki_path.exists():
            print(f"Wiki path not found: {self.wiki_path}")
            return

        for md_file in self.wiki_path.glob("*.md"):
            if md_file.name.startswith('.'):
                continue

            try:
                with open(md_file, 'r', encoding='utf-8') as f:
                    content = f.read()
                    self.documents[md_file.name] = {
                        'content': content,
                        'path': str(md_file)
                    }
                    self.index_document(md_file.name, content)
            except Exception as e:
                print(f"Error loading {md_file.name}: {e}")

        print(f"Loaded {len(self.documents)} documents")

    def index_document(self, filename: str, content: str):
        """Create searchable index for a document"""
        # Extract packet opcodes
        opcodes = re.findall(r'0x[0-9A-Fa-f]{4}', content)
        # Extract packet names
        packet_names = re.findall(r'[A-Z_]+_[A-Z_]+', content)
        # Extract error codes
        error_codes = re.findall(r'[A-Z_]+_ERROR', content)

        self.index[filename] = {
            'opcodes': list(set(opcodes)),
            'packet_names': list(set(packet_names)),
            'error_codes': list(set(error_codes)),
            'content_lower': content.lower()
        }

    def search(self, query: str, limit: int = 10) -> List[Dict]:
        """Search documents for relevant information"""
        query_lower = query.lower()
        results = []

        # Search in all documents
        for filename, doc_data in self.documents.items():
            content = doc_data['content']
            index_data = self.index.get(filename, {})

            # Calculate relevance score
            score = 0
            matches = []

            # Exact opcode matches
            if '0x' in query_lower:
                opcodes_in_query = re.findall(r'0x[0-9A-Fa-f]{4}', query)
                for opcode in opcodes_in_query:
                    if opcode.upper() in [op.upper() for op in index_data.get('opcodes', [])]:
                        score += 10
                        matches.append(f"Opcode: {opcode}")

            # Packet name matches
            packet_matches = []
            for packet_name in index_data.get('packet_names', []):
                if packet_name.lower() in query_lower or query_lower in packet_name.lower():
                    score += 5
                    packet_matches.append(packet_name)

            if packet_matches:
                matches.append(f"Packets: {', '.join(packet_matches[:3])}")

            # Content keyword matches
            keywords = query_lower.split()
            content_matches = 0
            for keyword in keywords:
                if len(keyword) > 2:  # Skip very short words
                    if keyword in index_data.get('content_lower', ''):
                        content_matches += 1

            score += content_matches * 2

            # Error code matches
            if 'error' in query_lower:
                error_matches = [err for err in index_data.get('error_codes', [])
                                 if err.lower() in query_lower]
                if error_matches:
                    score += 8
                    matches.append(f"Errors: {', '.join(error_matches)}")

            if score > 0:
                # Extract relevant excerpt
                excerpt = self.extract_relevant_excerpt(content, query, 300)

                results.append({
                    'filename': filename,
                    'score': score,
                    'matches': matches,
                    'excerpt': excerpt,
                    'path': doc_data['path']
                })

        # Sort by relevance score
        results.sort(key=lambda x: x['score'], reverse=True)
        return results[:limit]

    def extract_relevant_excerpt(self, content: str, query: str, max_length: int = 300) -> str:
        """Extract relevant excerpt from content based on query"""
        content_lower = content.lower()
        query_lower = query.lower()

        # Find the first occurrence of any query term
        best_pos = len(content)
        for term in query_lower.split():
            if len(term) > 2:
                pos = content_lower.find(term)
                if pos != -1 and pos < best_pos:
                    best_pos = pos

        if best_pos == len(content):
            # No specific match found, return beginning
            return content[:max_length] + "..." if len(content) > max_length else content

        # Extract excerpt around the match
        start = max(0, best_pos - max_length // 2)
        end = min(len(content), start + max_length)

        excerpt = content[start:end]
        if start > 0:
            excerpt = "..." + excerpt
        if end < len(content):
            excerpt = excerpt + "..."

        return excerpt

    def get_document(self, filename: str) -> Optional[str]:
        """Get full content of a specific document"""
        doc_data = self.documents.get(filename)
        return doc_data['content'] if doc_data else None

    def list_packets_by_category(self, category: str) -> List[str]:
        """List packets by category"""
        category_lower = category.lower()
        packets = []

        for filename, index_data in self.index.items():
            if category_lower in filename.lower():
                packets.extend(index_data.get('opcodes', []))

        return list(set(packets))

    def get_packet_info(self, opcode: str) -> Optional[Dict]:
        """Get information about a specific packet opcode"""
        for filename, index_data in self.index.items():
            if opcode.upper() in [op.upper() for op in index_data.get('opcodes', [])]:
                content = self.documents[filename]['content']
                return {
                    'filename': filename,
                    'content': content,
                    'opcodes': index_data.get('opcodes', [])
                }
        return None


def main():
    parser = argparse.ArgumentParser(
        description='Silkroad Protocol Reference Tool')
    parser.add_argument('query', nargs='*', help='Search query')
    parser.add_argument('--wiki-path', default='../SilkroadDoc.wiki',
                        help='Path to Silkroad wiki directory')
    parser.add_argument('--limit', type=int, default=5,
                        help='Maximum number of results')
    parser.add_argument('--list-packets', action='store_true',
                        help='List all packet opcodes')
    parser.add_argument('--category', help='Filter by category')

    args = parser.parse_args()

    # Adjust wiki path relative to script location
    script_dir = Path(__file__).parent
    wiki_path = script_dir / "../../../../../SilkroadDoc.wiki"

    # If relative path doesn't work, try absolute path
    if not wiki_path.exists():
        wiki_path = Path("E:/ISROR_Tools/SilkroadDoc.wiki")

    ref = SilkroadProtocolReference(str(wiki_path))

    if args.list_packets:
        if args.category:
            packets = ref.list_packets_by_category(args.category)
            print(f"Packet opcodes in category '{args.category}':")
            for packet in sorted(packets):
                print(f"  {packet}")
        else:
            all_packets = set()
            for index_data in ref.index.values():
                all_packets.update(index_data.get('opcodes', []))
            print("All packet opcodes:")
            for packet in sorted(all_packets):
                print(f"  {packet}")
        return

    if not args.query:
        print("Usage: python silkroad_reference.py <query>")
        print(
            "Or: python silkroad_reference.py --list-packets [--category <cat>]")
        return

    query = ' '.join(args.query)
    results = ref.search(query, args.limit)

    if not results:
        print(f"No results found for: {query}")
        return

    print(f"\n🔍 Search results for: '{query}'\n")

    for i, result in enumerate(results, 1):
        print(f"{i}. 📄 {result['filename']}")
        print(f"   📊 Relevance: {result['score']}")
        if result['matches']:
            print(f"   🎯 Matches: {', '.join(result['matches'])}")
        print(f"   📝 Excerpt: {result['excerpt']}")
        print()


if __name__ == '__main__':
    main()
