#!/usr/bin/env python3
"""
Silkroad Protocol Query Tool
Query the Silkroad protocol documentation using natural language
"""

import json
import re
from pathlib import Path
from typing import Dict, List, Optional, Tuple
import argparse


class SilkroadQueryTool:
    def __init__(self, index_path: str, wiki_path: str):
        self.index_path = Path(index_path)
        self.wiki_path = Path(wiki_path)
        self.index_data = None
        self.documents = {}

        self.load_index()
        self.load_documents()

    def load_index(self):
        """Load the packet index"""
        try:
            with open(self.index_path, 'r', encoding='utf-8') as f:
                self.index_data = json.load(f)
            print(
                f"Loaded index with {self.index_data['total_packets']} packets")
        except Exception as e:
            print(f"Error loading index: {e}")
            self.index_data = {'packets': {},
                               'categories': {}, 'errors': [], 'systems': []}

    def load_documents(self):
        """Load document contents for detailed queries"""
        if not self.wiki_path.exists():
            print(f"Wiki path not found: {self.wiki_path}")
            return

        for md_file in self.wiki_path.glob("*.md"):
            if md_file.name.startswith('.'):
                continue
            try:
                with open(md_file, 'r', encoding='utf-8') as f:
                    self.documents[md_file.name] = f.read()
            except Exception as e:
                print(f"Error loading {md_file.name}: {e}")

    def query(self, question: str) -> str:
        """Process a natural language query about Silkroad protocol"""
        question_lower = question.lower()

        # Direct opcode queries
        opcodes = re.findall(r'0x[0-9a-fA-F]{4}', question)
        if opcodes:
            return self.query_opcodes(opcodes)

        # Packet name queries
        if any(word in question_lower for word in ['packet', 'message', 'opcode']):
            return self.query_packets(question)

        # Authentication queries
        if any(word in question_lower for word in ['login', 'auth', 'authentication', 'certification']):
            return self.query_authentication()

        # System queries
        if 'party' in question_lower:
            return self.query_party_system()
        elif 'guild' in question_lower:
            return self.query_guild_system()
        elif 'trade' in question_lower or 'exchange' in question_lower:
            return self.query_trading_system()
        elif 'stall' in question_lower or 'market' in question_lower:
            return self.query_stall_system()
        elif 'inventory' in question_lower or 'equipment' in question_lower:
            return self.query_inventory_system()
        elif 'combat' in question_lower or 'skill' in question_lower:
            return self.query_combat_system()
        elif 'movement' in question_lower or 'entity' in question_lower:
            return self.query_movement_system()
        elif 'chat' in question_lower or 'communication' in question_lower:
            return self.query_chat_system()

        # Error code queries
        if 'error' in question_lower:
            return self.query_error_codes(question)

        # File format queries
        if any(word in question_lower for word in ['format', 'file', 'jmx', 'silkcfg']):
            return self.query_file_formats(question)

        # General overview
        if any(word in question_lower for word in ['overview', 'summary', 'general', 'how']):
            return self.general_overview()

        # Category queries
        for category in self.index_data.get('categories', {}):
            if category.lower() in question_lower:
                return self.query_category(category)

        # Fallback search
        return self.search_documents(question)

    def query_opcodes(self, opcodes: List[str]) -> str:
        """Query specific opcodes"""
        results = []
        for opcode in opcodes:
            opcode_upper = opcode.upper()
            packet_data = self.index_data['packets'].get(opcode_upper)

            if packet_data:
                result = f"## {opcode_upper}\n\n"
                result += f"**Categories:** {', '.join(packet_data['categories'])}\n\n"
                result += f"**Documents:** {', '.join(packet_data['documents'])}\n\n"

                if packet_data['description']:
                    result += f"**Description:**\n{packet_data['description']}\n\n"

                # Try to get full document content
                for doc_name in packet_data['documents']:
                    if doc_name in self.documents:
                        content = self.documents[doc_name]
                        # Extract relevant sections
                        lines = content.split('\n')
                        relevant_lines = []
                        in_relevant_section = False

                        for line in lines:
                            if opcode_upper in line.upper():
                                in_relevant_section = True
                            elif line.startswith('#') and in_relevant_section and len(relevant_lines) > 5:
                                break

                            if in_relevant_section:
                                relevant_lines.append(line)

                        if relevant_lines:
                            result += f"**Full Documentation ({doc_name}):**\n```\n"
                            # Limit output
                            result += '\n'.join(relevant_lines[:50])
                            result += "\n```\n\n"
                            break

                results.append(result)
            else:
                results.append(
                    f"## {opcode_upper}\n\nOpcode not found in documentation.\n\n")

        return '\n'.join(results)

    def query_packets(self, question: str) -> str:
        """Query packet-related information"""
        question_lower = question.lower()

        # Find relevant packets
        relevant_packets = []
        for opcode, packet_data in self.index_data['packets'].items():
            # Check if question matches packet categories or documents
            if any(cat.lower() in question_lower for cat in packet_data['categories']):
                relevant_packets.append((opcode, packet_data))
            elif any(doc.lower().replace('.md', '').replace('_', ' ') in question_lower
                     for doc in packet_data['documents']):
                relevant_packets.append((opcode, packet_data))

        if relevant_packets:
            result = f"Found {len(relevant_packets)} relevant packets:\n\n"
            for opcode, packet_data in relevant_packets[:10]:  # Limit to 10
                result += f"- **{opcode}**: {', '.join(packet_data['categories'])} - {', '.join(packet_data['documents'])}\n"
            return result
        else:
            return "No specific packets found. Try a more general query or check available categories."

    def query_authentication(self) -> str:
        """Query authentication system"""
        auth_packets = []
        for opcode, packet_data in self.index_data['packets'].items():
            if 'Authentication' in packet_data['categories'] or \
               any('auth' in doc.lower() for doc in packet_data['documents']):
                auth_packets.append((opcode, packet_data))

        result = "# Silkroad Authentication System\n\n"
        result += "The authentication system handles login, character selection, and certification.\n\n"
        result += "## Key Packets:\n\n"

        for opcode, packet_data in auth_packets[:15]:
            result += f"- **{opcode}**: {', '.join(packet_data['documents'])}\n"

        result += "\n## Process Flow:\n"
        result += "1. Client connects to Gateway Server\n"
        result += "2. CERTIFICATION_REQ (0x6003) - Initial certification\n"
        result += "3. HANDSHAKE (0x5000/0x9000) - Security handshake\n"
        result += "4. LOGIN process through Gateway\n"
        result += "5. Character selection and Agent server connection\n"

        return result

    def query_party_system(self) -> str:
        """Query party system"""
        party_packets = [p for p in self.index_data['packets'].values()
                         if 'Party' in p['categories'] or
                         any('party' in doc.lower() for doc in p['documents'])]

        result = "# Silkroad Party System\n\n"
        result += "Parties allow players to group together for cooperative gameplay.\n\n"
        result += f"## Party Packets ({len(party_packets)}):\n\n"

        for packet in party_packets:
            result += f"- **{packet['opcode']}**: {', '.join(packet['documents'])}\n"

        return result

    def query_guild_system(self) -> str:
        """Query guild system"""
        guild_packets = [p for p in self.index_data['packets'].values()
                         if 'Guild' in p['categories'] or
                         any('guild' in doc.lower() for doc in p['documents'])]

        result = "# Silkroad Guild System\n\n"
        result += "Guilds provide persistent player organizations with shared benefits.\n\n"
        result += f"## Guild Packets ({len(guild_packets)}):\n\n"

        for packet in guild_packets:
            result += f"- **{packet['opcode']}**: {', '.join(packet['documents'])}\n"

        return result

    def query_trading_system(self) -> str:
        """Query trading/exchange system"""
        trade_packets = [p for p in self.index_data['packets'].values()
                         if any(term in ' '.join(p['documents']).lower()
                                for term in ['exchange', 'trade'])]

        result = "# Silkroad Trading System\n\n"
        result += "Player-to-player item trading with confirmation system.\n\n"
        result += f"## Trading Packets ({len(trade_packets)}):\n\n"

        for packet in trade_packets:
            result += f"- **{packet['opcode']}**: {', '.join(packet['documents'])}\n"

        return result

    def query_stall_system(self) -> str:
        """Query stall/marketplace system"""
        stall_packets = [p for p in self.index_data['packets'].values()
                         if any('stall' in doc.lower() for doc in p['documents'])]

        result = "# Silkroad Stall System\n\n"
        result += "Player-run shops and marketplace system.\n\n"
        result += f"## Stall Packets ({len(stall_packets)}):\n\n"

        for packet in stall_packets:
            result += f"- **{packet['opcode']}**: {', '.join(packet['documents'])}\n"

        return result

    def query_inventory_system(self) -> str:
        """Query inventory/equipment system"""
        inv_packets = [p for p in self.index_data['packets'].values()
                       if any(term in ' '.join(p['documents']).lower()
                              for term in ['inventory', 'equipment'])]

        result = "# Silkroad Inventory System\n\n"
        result += "Item management, equipment, and inventory operations.\n\n"
        result += f"## Inventory Packets ({len(inv_packets)}):\n\n"

        for packet in inv_packets:
            result += f"- **{packet['opcode']}**: {', '.join(packet['documents'])}\n"

        return result

    def query_combat_system(self) -> str:
        """Query combat/skill system"""
        combat_packets = [p for p in self.index_data['packets'].values()
                          if any(term in ' '.join(p['documents']).lower()
                                 for term in ['skill', 'combat', 'entity'])]

        result = "# Silkroad Combat System\n\n"
        result += "Skills, damage, PvP, and battle mechanics.\n\n"
        result += f"## Combat Packets ({len(combat_packets)}):\n\n"

        for packet in combat_packets:
            result += f"- **{packet['opcode']}**: {', '.join(packet['documents'])}\n"

        return result

    def query_movement_system(self) -> str:
        """Query movement/entity system"""
        move_packets = [p for p in self.index_data['packets'].values()
                        if any(term in ' '.join(p['documents']).lower()
                               for term in ['movement', 'entity', 'teleport'])]

        result = "# Silkroad Movement System\n\n"
        result += "Entity positioning, navigation, and teleportation.\n\n"
        result += f"## Movement Packets ({len(move_packets)}):\n\n"

        for packet in move_packets:
            result += f"- **{packet['opcode']}**: {', '.join(packet['documents'])}\n"

        return result

    def query_chat_system(self) -> str:
        """Query chat/communication system"""
        chat_packets = [p for p in self.index_data['packets'].values()
                        if 'Communication' in p['categories'] or
                        any('chat' in doc.lower() for doc in p['documents'])]

        result = "# Silkroad Chat System\n\n"
        result += "Player communication, notices, and messaging.\n\n"
        result += f"## Chat Packets ({len(chat_packets)}):\n\n"

        for packet in chat_packets:
            result += f"- **{packet['opcode']}**: {', '.join(packet['documents'])}\n"

        return result

    def query_error_codes(self, question: str) -> str:
        """Query error codes"""
        errors = self.index_data.get('errors', [])
        result = "# Silkroad Error Codes\n\n"
        result += f"Found {len(errors)} documented error codes:\n\n"

        # Filter relevant errors
        question_lower = question.lower()
        relevant_errors = [err for err in errors if any(word in err.lower()
                                                        for word in question_lower.split() if len(word) > 3)]

        if relevant_errors:
            for error in relevant_errors[:20]:
                result += f"- {error}\n"
        else:
            for error in errors[:20]:
                result += f"- {error}\n"

        return result

    def query_file_formats(self, question: str) -> str:
        """Query file formats"""
        formats = []
        question_lower = question.lower()

        if 'jmx' in question_lower:
            formats.append(("JMX", "3D model and animation files"))
        if 'silkcfg' in question_lower or 'config' in question_lower:
            formats.append(("SilkCfg", "Configuration files"))
        if 'sroption' in question_lower:
            formats.append(("SROptionSet", "Game options and settings"))

        result = "# Silkroad File Formats\n\n"

        if formats:
            for name, desc in formats:
                result += f"## {name}\n{desc}\n\n"
        else:
            result += "Available formats: JMX, SilkCfg, SROptionSet, AINavData, ModData\n\n"
            result += "Use specific format names in your query for detailed information.\n"

        return result

    def query_category(self, category: str) -> str:
        """Query packets by category"""
        cat_packets = self.index_data['categories'].get(category, [])

        result = f"# {category} Packets\n\n"
        result += f"Found {len(cat_packets)} packets in this category:\n\n"

        for opcode in cat_packets[:50]:  # Limit output
            packet_data = self.index_data['packets'].get(opcode, {})
            docs = ', '.join(packet_data.get('documents', []))
            result += f"- **{opcode}**: {docs}\n"

        return result

    def general_overview(self) -> str:
        """Provide general overview"""
        categories = self.index_data.get('categories', {})
        total_packets = self.index_data.get('total_packets', 0)

        result = "# Silkroad Online Protocol Overview\n\n"
        result += f"**Total Packets Documented:** {total_packets}\n\n"
        result += "**Protocol Architecture:**\n"
        result += "- Gateway Server: Initial connection and authentication\n"
        result += "- Agent Server: Game world and player interactions\n"
        result += "- Download Server: File transfer and patching\n\n"
        result += "**Categories:**\n\n"

        for category, packets in categories.items():
            result += f"- **{category}**: {len(packets)} packets\n"

        result += "\n**Key Systems:**\n"
        result += "- Authentication & Certification\n"
        result += "- Character Management\n"
        result += "- Inventory & Equipment\n"
        result += "- Combat & Skills\n"
        result += "- Party & Guild systems\n"
        result += "- Trading & Marketplace\n"
        result += "- Chat & Communication\n"

        return result

    def search_documents(self, query: str) -> str:
        """Fallback document search"""
        query_lower = query.lower()
        results = []

        for doc_name, content in self.documents.items():
            if query_lower in content.lower():
                # Find relevant excerpt
                lines = content.split('\n')
                for i, line in enumerate(lines):
                    if query_lower in line.lower():
                        start = max(0, i - 2)
                        end = min(len(lines), i + 8)
                        excerpt = '\n'.join(lines[start:end])
                        results.append({
                            'document': doc_name,
                            'excerpt': excerpt
                        })
                        break

        if results:
            result = f"Found {len(results)} relevant documents:\n\n"
            for res in results[:5]:
                result += f"## {res['document']}\n```\n{res['excerpt']}\n```\n\n"
            return result
        else:
            return "No specific information found. Try queries like 'authentication', 'party system', '0x6003', or 'error codes'."


def main():
    parser = argparse.ArgumentParser(
        description='Silkroad Protocol Query Tool')
    parser.add_argument('query', nargs='*', help='Natural language query')
    parser.add_argument('--index', default='packet_index.json',
                        help='Packet index JSON file')
    parser.add_argument('--wiki-path', default='../../../SilkroadDoc.wiki',
                        help='Path to Silkroad wiki directory')

    args = parser.parse_args()

    # Adjust paths
    script_dir = Path(__file__).parent
    index_path = script_dir / args.index
    wiki_path = script_dir / args.wiki_path

    # Fallback to absolute path
    if not wiki_path.exists():
        wiki_path = Path("E:/ISROR_Tools/SilkroadDoc.wiki")

    if not args.query:
        print("Usage: python query_tool.py <your question about Silkroad protocol>")
        print("\nExamples:")
        print("  python query_tool.py 'How does authentication work?'")
        print("  python query_tool.py 'Show me party system packets'")
        print("  python query_tool.py 'What is 0x6003?'")
        print("  python query_tool.py 'List all error codes'")
        return

    query_tool = SilkroadQueryTool(str(index_path), str(wiki_path))
    question = ' '.join(args.query)

    print(f"🔍 Query: {question}\n")
    result = query_tool.query(question)
    print(result)


if __name__ == '__main__':
    main()
