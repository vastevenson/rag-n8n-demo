# Local RAG with n8n

Fully local RAG pipeline: upload PDFs, ask questions, nothing leaves your machine.

**Stack:** Ollama (qwen2:0.5b + nomic-embed-text) · Qdrant · n8n

## Prerequisites

- Docker Desktop installed and running

## Setup (one time, needs internet)

```bash
git clone <this-repo>
cd local-rag-n8n
./setup.sh
```

This pulls Docker images and models (~1.8 GB), starts containers, and creates the vector collection.

## n8n Configuration (one time)

1. Open http://localhost:5678 — create an owner account (local only)
2. **Settings → Credentials → Add Credential:**
   - **Ollama API** — Base URL: `http://ollama:11434`
   - **Qdrant API** — URL: `http://qdrant:6333` (API Key: leave blank)
3. **Workflows → Import from File:**
   - `n8n-workflow-ingest.json`
   - `n8n-workflow-query-chat.json`
4. Open each workflow, click nodes with red badges, assign the matching credential (Ollama or Qdrant), save
5. **Activate both workflows** (toggle top-right)

## Usage

### Upload a PDF
Open the **RAG - Ingest PDF** workflow → click the Form Trigger node → copy the **Production URL** → open it in your browser → upload PDF.

### Query
Open the **RAG - Query (Chat)** workflow → click **Chat** button (bottom-right) → ask questions.

## Subsequent runs (no internet needed)

```bash
cd local-rag-n8n
docker compose up -d
```

## Commands

```bash
docker compose down        # stop (keeps data)
docker compose down -v     # stop and wipe everything
docker compose logs -f n8n # check logs
```
