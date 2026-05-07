#!/bin/bash
set -e

DIR="$(cd "$(dirname "$0")" && pwd)"
echo "=== Local RAG n8n Setup ==="
echo "Requires: Docker Desktop + internet (first run only, to pull images/models)"
echo ""

# 1. Start the stack (pulls images if not cached)
echo "[1/3] Starting containers..."
cd "$DIR"
docker compose up -d
echo ""

# 2. Wait for models to download
echo "[2/3] Waiting for Ollama models to download (~400 MB first time)..."
echo "  (run 'docker logs -f rag-ollama-pull' in another terminal to watch progress)"
while docker ps --filter "name=rag-ollama-pull" --filter "status=running" -q | grep -q .; do
  sleep 5
done
echo "  Models ready."
echo ""

# 3. Create Qdrant collection
echo "[3/3] Creating Qdrant vector collection..."
sleep 3
curl -s -X PUT http://localhost:6333/collections/rag_docs \
  -H "Content-Type: application/json" \
  -d '{"vectors":{"size":384,"distance":"Cosine"}}' | python3 -c "import json,sys; d=json.load(sys.stdin); print('  Done.' if d.get('result') else '  Already exists.')"
echo ""

echo "=== Ready! ==="
echo ""
echo "  1. Open http://localhost:5678"
echo "  2. Create an owner account (local only)"
echo "  3. Settings -> Credentials -> Add:"
echo "     - Ollama API:  Base URL = http://ollama:11434"
echo "     - Qdrant API:  URL = http://qdrant:6333  (leave API Key blank)"
echo "  4. Workflows -> Import from File:"
echo "     - n8n-workflow-ingest.json"
echo "     - n8n-workflow-query-chat.json"
echo "  5. Fix red credential badges on nodes, save, activate both"
echo "  6. Upload PDF: open Ingest workflow -> Form Trigger node -> Production URL"
echo "  7. Query: open Query (Chat) workflow -> Chat button (bottom-right)"
echo ""
echo "Subsequent runs (no internet needed):"
echo "  cd $DIR && docker compose up -d"
echo ""
echo "Stop:  docker compose down"
echo "Wipe:  docker compose down -v"
