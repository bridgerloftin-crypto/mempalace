"""
Waverly Memory — MemPalace integration for Waverly's scripts.
Provides recall (search) and remember (store) for both the daemon and bot listener.
"""

import os, sys
sys.path.insert(0, os.path.join(os.path.expanduser('~'), 'Library/Python/3.9/lib/python/site-packages'))

from datetime import datetime
from pathlib import Path

PALACE_PATH = str(Path.home() / '.mempalace' / 'palace')
_collection = None


def _get_collection():
    global _collection
    if _collection is None:
        from mempalace.palace import get_collection
        _collection = get_collection(PALACE_PATH)
    return _collection


def recall(query, limit=3):
    """Search mempalace for relevant context. Returns formatted string for LLM system prompt."""
    try:
        col = _get_collection()
        results = col.query(query_texts=[query], n_results=limit)
        docs = results.get('documents', [[]])[0]
        if not docs:
            return ""
        context_parts = []
        for doc in docs:
            # Trim to ~300 chars each to keep context reasonable
            trimmed = doc[:400].strip()
            if trimmed:
                context_parts.append(trimmed)
        if context_parts:
            joined = '\n---\n'.join(context_parts)
            return f"\n[MEMORY]\n{joined}\n[/MEMORY]\n"
    except Exception as e:
        pass  # Don't break the bot if mempalace fails
    return ""


def remember(content, source="telegram"):
    """Store a memory for later mining. Writes to live_memories/ for batch processing."""
    try:
        ts = datetime.now().strftime('%Y%m%d_%H%M%S')
        mem_dir = Path.home() / '.mempalace' / 'live_memories'
        mem_dir.mkdir(parents=True, exist_ok=True)
        mem_file = mem_dir / f"{source}_{ts}.md"
        header = f"# {source} — {datetime.now().strftime('%Y-%m-%d %H:%M')}"
        mem_file.write_text(f"{header}\n\n{content}\n")
        return str(mem_file)
    except Exception:
        return None


def remember_and_index(content, source="telegram", wing="waverly", room="general"):
    """Store AND immediately index a memory into the palace."""
    try:
        col = _get_collection()
        ts = datetime.now().isoformat()
        doc_id = f"{source}_{ts}"
        col.add(
            documents=[content],
            metadatas=[{"wing": wing, "room": room, "source": source, "filed_at": ts}],
            ids=[doc_id]
        )
        return doc_id
    except Exception:
        # Fall back to file-based storage
        return remember(content, source)


def remember_conversation(user_name, user_msg, bot_reply, source="telegram"):
    """Store a conversation exchange immediately in the palace."""
    ts = datetime.now().strftime('%Y-%m-%d %H:%M')
    content = f"[{ts}] {user_name}: {user_msg}\nWaverly: {bot_reply}"
    return remember_and_index(content, source=source, room="conversations")
