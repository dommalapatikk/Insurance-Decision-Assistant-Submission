# Insurance Decision Assistant

An assignment project that grows the existing Compare Insurance experience in two
steps:

1. **Week 2 — Insurance Evidence Explorer:** a document-grounded RAG experience
   for explaining Swiss basic health-insurance rules and trade-offs, alongside
   exact premiums from the existing deterministic comparison capability.
2. **Week 3 — Insurance Decision Assistant:** a stateful LangGraph agent that
   coordinates cited guidance and verified comparison tools to prepare a
   reviewable, informational comparison brief.

The project is code-based and does not use n8n. The existing Compare Insurance
application is the product and domain foundation; this repository is a separate
assignment implementation and must not alter or redeploy the existing live app.

## Repository map

```text
ASSIGNMENT_PLAN.md       # combined Week 2 + Week 3 submission plan
week-2/
  PRD.md
  SOLUTION.md
week-3/
  PRD.md
  SOLUTION.md
```

The combined deliverable is [ASSIGNMENT_PLAN.md](./ASSIGNMENT_PLAN.md). The
week-specific files remain as editable working drafts.

## Current status

- **Week 3 is the active submission track.** Its typed application core,
  LangGraph workflow, API, and comparison-service adapter have passing tests.
- Week 2 includes a local RAG demo, authored source summaries, OpenAI
  embeddings/generation adapters, SQLite for local vector storage, and a
  Pinecone adapter for hosted vector storage.
- The hosted Week 2 index was populated with 11 chunks using OpenAI embeddings;
  the deployed app returned a cited answer in one live smoke question.
- Week 2 demo: https://insurance-evidence-explorer.vercel.app. Its question API
  requires the app-level demo code; this does not make the URL private or impose
  a hard billing cap.
- The Vercel production deployment was uploaded from the public repository with
  the CLI; GitHub auto-deploy is not connected yet.
- The provider-free Week 2 smoke report measures 11/11 HitRate@5 on its 11
  answerable questions. This small-corpus result is not a quality claim; the
  OpenAI-backed evaluation and human answer/citation review remain pending.
- `make check` passes 46 Week 2 tests and 24 Week 3 tests.
- The Vercel demo requires an app-level access code for paid question requests.
  This does not make the URL private or impose a hard billing cap.
- No insurer satisfaction score is approved for display. A score may be added
  only after its source, method, coverage, date, and reuse terms are validated.
- Week 3 end-to-end evaluation, browser UI, and separate deployment remain
  outstanding. Existing Compare Insurance production remains unchanged.

## Product and safety boundaries

- Premium values, eligibility, ranking, and savings come only from the
  deterministic Compare Insurance application capability.
- RAG explains source documents; it must not calculate or infer premiums.
- An agent may prepare an informational brief but cannot contact an insurer,
  submit an application, cancel a policy, or change coverage.
- If evidence is insufficient or conflicting, the experience says so and
  abstains rather than guessing.
- Do not commit API keys, cohort codes, personal data, or copied insurer
  material without checking its licence and terms.

## Proposed implementation stack

- Domain-driven design with framework-independent domain logic, application
  use cases, ports, and infrastructure adapters.
- Python and FastAPI for the local Week 2 API; SQLite for local vectors.
- OpenAI embeddings/generation and Pinecone for the planned hosted Week 2 path.
- LangGraph for Week 3 workflow state and control flow.
- Read-only integration with the existing Compare Insurance API.
- A separate web UI/deployment for the assignment V2.
- No n8n. Optional tracing remains disabled pending access and privacy review.
- Test-driven development: write a failing test before implementing each
  behavior, then refactor with the test suite green.

See each week's PRD for requirements and solution design. These documents are
not authorization to activate paid services, publish a rating, or deploy.

## Local checks

The Week 2 core uses standard-library components; Week 3 uses LangGraph for
orchestration. The local tests use test doubles, so they do not require live
API credentials or consume academy credits:

```sh
make check-week-3
# Or run both suites:
make check
```

Live provider calls, Week 2 retrieval integration into the Week 3 graph,
end-to-end evaluation, a browser UI, and deployment remain to be verified or
completed. Do not use mock or generated premium results as a production
fallback.
