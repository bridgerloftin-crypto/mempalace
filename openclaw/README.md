# OpenClaw MemPalace Overlay

Custom configs and scripts for the OpenClaw agent network's mempalace integration.

## Machines

| Machine | Hostname | User | Role |
|---------|----------|------|------|
| Clawdio | macbook-air-15 | Clawdio | Bridger's Mac — Forge, Lumino, subagents |
| Birddog | jwas-macbook-pro | birddog | Jennifer's Mac — Waverly |

## Agents

| Agent | Config | Role | Model |
|-------|--------|------|-------|
| Forge | forge.json | CLI build agent | Claude Opus 4.6 |
| Lumino | lumino.json | Orchestrator | Qwen 3.6 Plus (via Alibaba) |
| Scout | scout.json | Business research | Llama 4 Scout (via Groq) |
| Maverick | maverick.json | Deep reasoning | Claude Sonnet 4.6 |
| Deeds | deeds.json | Real estate research | Kimi K2 (via Groq) |
| Moneybags | moneybags.json | Trading/arbitrage | Qwen3 32B (via Groq) |
| Waverly | waverly.json | Marketing assistant | Llama 4 Scout (via Groq) |

## Setup

```bash
# Clawdio (Bridger's Mac)
./openclaw/setup.sh clawdio

# Birddog (Jennifer's Mac)
./openclaw/setup.sh birddog
```

## What's Custom

- `agents/` — Agent JSON configs for mempalace (identity, focus areas, rules)
- `scripts/waverly_memory.py` — Python module for Waverly's real-time mempalace search/store
- `config_*.json` — Per-machine mempalace configs
- `identity_*.txt` — Per-agent identity files
- `setup.sh` — One-command install for either machine

## ChromaDB Notes

The palace DB was created with chromadb <0.5. If upgrading chromadb, the HNSW segment dirs in `~/.mempalace/palace/` (UUID-named folders) may need to be deleted so chromadb rebuilds them. The SQLite data survives — only the vector index needs rebuilding. Also patch the collection config:

```python
from chromadb.api.configuration import CollectionConfigurationInternal
import sqlite3
config = CollectionConfigurationInternal().to_json_str()
conn = sqlite3.connect("~/.mempalace/palace/chroma.sqlite3")
conn.execute("UPDATE collections SET config_json_str = ?", (config,))
conn.commit()
```
