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

- Week 2 now has a runnable local FastAPI/UI and official-source smoke
  pipeline. The frozen 15-question provider-free baseline is not yet
  submission-ready: 4/15 correct, HitRate@5 0.0 for fixed and semantic chunks.
- Week 2 has a tested, provider-neutral core for document chunking, corpus
  embedding/index orchestration, evidence-threshold abstention, citation
  validation, source metadata checks, and standard retrieval evaluation
  metrics. The local core suite currently has 23 passing tests.
- Week 3 now has a tested, framework-independent application core for required
  input clarification, municipality ambiguity, read-only capability
  orchestration, output validation, cited guidance, and bounded transient
  retries. Its LangGraph adapter exposes validation, location resolution,
  comparison, guidance retrieval, and review preparation as graph nodes.
- Pinecone is the only cohort service confirmed as activated by the project
  owner. Model, tracing, and optional search service access must be checked
  before implementation.
- No insurer satisfaction score is approved for display. A score may be added
  only after its source, method, coverage, date, and reuse terms are validated.
- No live API/UI or deployment is included yet; existing Compare Insurance
  production remains unchanged.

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
- Python with LangChain for document loading and retrieval.
- Pinecone as the vector store, subject to the user's activated account.
- LangGraph for Week 3 workflow state and control flow.
- FastAPI for assignment-specific backend endpoints if the existing API cannot
  safely expose the required read-only capabilities.
- A separate web UI/deployment for the assignment V2.
- One activated cohort model provider; LangSmith or Langfuse only if access is
  confirmed and privacy-safe tracing is configured.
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

Live location/comparison adapters, Week 2 retrieval integration, the API/UI,
end-to-end evaluation, and deployment remain to be implemented and verified.
Do not use mock or generated premium results as a production fallback.
