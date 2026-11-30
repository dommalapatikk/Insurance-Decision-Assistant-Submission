# Insurance Decision Assistant — Assignment Plan

**Combined Week 2 and Week 3 requirements and solution architecture**

This document combines the Week 2 and Week 3 PRDs and solution designs. Week 2 is the RAG foundation; Week 3 evolves it into a stateful agent. Week 3 is the active submission track so the user can meet its constraints and record the Loom demo. The Week 3 core is developed behind typed ports. DDD and test-driven development apply to both. The project is separate from the existing Compare Insurance product, uses no n8n, and does not change the existing production deployment.

## Current implementation status

The Week 2 core has 46 passing tests and includes an 11-summary official-source corpus, local BM25 retrieval, OpenAI adapters, SQLite local vector storage, Pinecone REST integration, and a FastAPI demo. Its provider-free smoke report records 11/11 HitRate@5 across 11 answerable questions; this small-corpus result is not a quality claim. The live indexer embedded and uploaded 11 chunks to Pinecone, and one authenticated question returned a cited answer from the deployed demo at https://insurance-evidence-explorer.vercel.app. The full OpenAI-backed evaluation and human answer/citation review remain pending. Week 3 has 24 passing tests covering its application workflow, LangGraph routing, API, and comparison adapter contracts. Live end-to-end integration, Week 2 retrieval in the Week 3 graph, the ten-scenario evaluation, browser UI, and deployment remain pending.

---

## Week 2 — Insurance Evidence Explorer

### Week 2 PRD

## Week 2 PRD — Insurance Evidence Explorer

**Project:** Insurance Decision Assistant
**Assignment:** The Gen Academy, Week 2 — Build Your RAG Application
**Status:** Requirements draft; ready for a requirements grill, not implementation
**Product foundation:** Existing Compare Insurance app and public product
requirements
**Working language:** English
**Indexed source languages:** English, German, French, and Italian where
relevant sources are available
**Premium year:** 2027 for assignment examples where the source data supports it

### 1. One-liner

Insurance Evidence Explorer helps Swiss residents understand compulsory
health-insurance choices using cited official and insurer documents, alongside
exact 2027 premiums returned by the existing comparison capability; it abstains
when the evidence does not support an answer.

### 2. Problem and opportunity

The existing Compare Insurance app can compare official premiums and already
offers basic explanations. Residents may still need help understanding
deductibles, accident coverage, insurance models, switching rules, and the
trade-offs behind a lower premium. A document-grounded answer can make those
explanations verifiable without replacing the existing comparison engine or
duplicating Priminfo's official calculation.

The assignment MVP is an educational and evaluation deliverable, not a claim
that it is better than Priminfo or a substitute for an insurer's confirmation.

### 3. Users and use cases

#### Primary user

A person living in Switzerland who is comparing compulsory basic health
insurance and wants to understand what the displayed options mean.

#### Core use cases

1. Ask what an insurance model or deductible means and receive a concise,
   cited explanation.
2. Ask how accident coverage affects a comparison and receive a source-backed
   explanation without the system deciding legal eligibility for the user.
3. Ask about a switching rule or deadline and see its source and applicable
   date.
4. Ask how a displayed premium comparison was formed; receive the structured
   comparison result from the deterministic comparison capability, not a
   generated calculation.
5. Ask a question the corpus cannot answer and receive a clear abstention.
6. Ask a question where sources conflict or may be stale and receive a
   limitation notice rather than an invented reconciliation.

### 4. Scope

#### In scope

- A separate assignment V2 experience; the existing Compare Insurance
  production site remains unchanged.
- RAG Q&A over a documented corpus of primary sources relevant to Swiss
  compulsory basic insurance and the comparison's supported 2027 plans.
- Plain-language answers with source title, publisher, publication/effective
  date when available, retrieval date, and passage-level citation.
- A visible insufficient-evidence path and a source-conflict path.
- Integration with a read-only, typed premium-comparison capability where
  access is available.
- The separate assignment V2 may call the existing Compare Insurance
  production API for location and premium results using validated, minimal
  inputs; it must not change the production deployment or database.
- Inputs sent to the owned production API are limited to the fields needed for
  the requested comparison. The assignment must not create durable profile
  storage or send full comparison profiles to analytics.
- A controlled comparison of fixed-size and semantic chunking using the same
  corpus, embeddings, questions, and retrieval settings.
- Measurement of baseline retrieval and reranked retrieval.
- A 15-question evaluation report covering answerable, ambiguous,
  multi-document, out-of-scope, stale/conflicting, and unanswerable cases.
- Documentation, code, evaluation report, and a demo of five minutes or less.

#### Out of scope

- Replacing or modifying the existing Compare Insurance live product.
- Reimplementing premium calculation, eligibility, ranking, or savings logic in
  an LLM or RAG pipeline.
- Supplementary insurance, medical advice, subsidy eligibility, underwriting,
  or a total-healthcare-cost recommendation.
- Policy purchase, cancellation, insurer contact, or application submission.
- A public insurer quality ranking or a generated satisfaction score.
- A claim that the corpus includes every insurer document or is always current.
- n8n.

### 5. Corpus requirements

The initial corpus is bounded to documents directly relevant to 2027 Swiss
basic-insurance comparisons, not by an unprovable promise of including every
page:

- BAG/FOPH and Priminfo primary material on basic-insurance premiums, models,
  deductibles, accident cover, and switching rules.
- Relevant ch.ch public guidance.
- Official insurer documents that explain the basic-insurance products/models
  represented in the existing 2027 premium dataset, where publication terms
  permit use.
- Existing project source data may support structured comparisons, but it is
  not treated as prose evidence for policy explanations.

Index relevant primary sources in their original English, German, French, or
Italian language where available; answer in English for the MVP and cite the
original source. Do not silently translate source quotations as if they were
the original.

Each ingested document must retain publisher, canonical URL, title, source
language, document type, publication/effective date if known, fetch date,
checksum, licence/terms status, and premium year or validity period when
applicable. Raw downloaded files are immutable. Unknown dates and unresolved
reuse rights are marked explicitly and excluded from public-facing claims.

The collection must not claim completeness. The source manifest defines what
was actually included and the limits of coverage.

When sources differ, prefer current BAG/Priminfo or applicable legal text for
general rules, use ch.ch as supporting explanation, and use insurer documents
for that insurer's product specifics. Surface unresolved conflicts and dates;
do not silently select a preferred answer.

### 6. Functional requirements

#### FR-1 — Ingestion and provenance

The system can ingest supported HTML, PDF, and text sources, clean navigation
and boilerplate without removing meaningful headings, and retain citation
metadata through chunking and retrieval.

#### FR-2 — Retrieval

The system retrieves relevant passages using a declared vector retrieval
configuration. Exact terms such as model names, deductible amounts, and
official terms must remain retrievable. Retrieval settings and corpus version
are recorded for evaluation reproducibility.

#### FR-3 — Grounded answer

Answers must use retrieved evidence, cite the supporting sources, distinguish
source facts from user assumptions, and avoid unsupported legal conclusions.
The model must not introduce a factual assertion without evidence or a clear
qualification.

#### FR-4 — Abstention and conflict

When retrieved evidence is missing, below the configured evidence threshold,
out of scope, stale, or contradictory, the system must state the limitation,
show available relevant sources if useful, and avoid a success-shaped answer.

#### FR-5 — Premium boundary

Exact premium figures, eligibility, ranking, and savings are displayed from
typed responses supplied by the existing deterministic comparison use case.
The assignment calls the existing production API read-only for those results.
The model cannot perform premium arithmetic, create database queries, or
rewrite structured comparison values. If the production endpoint cannot be
used safely, pause integration and return for a decision rather than silently
substituting mock or generated prices.

#### FR-6 — Evaluation

Provide a 15-question test set with expected answerability, gold source/passages,
expected key facts, and expected abstention behavior. Report retrieval metrics
and answer-grounding results separately. Compare fixed-size and semantic
chunking, then compare the selected configuration before and after reranking.

#### FR-7 — Rating research gate

Satisfaction information is not part of the initial Week 2 acceptance scope.
Research may identify candidate public surveys. No score may be displayed until
the source's methodology, sample, coverage, recency, insurer identity mapping,
reuse terms, and presentation risks are reviewed and approved.

### 7. Non-functional requirements

- **Architecture:** Keep domain policy independent of FastAPI, LangChain,
  Pinecone, and model-provider SDKs. Application use cases depend on ports;
  infrastructure adapters implement those ports.
- **Development method:** Use test-driven development for parsing,
  chunk/provenance behavior, retrieval, citation validation, abstention,
  evaluation metrics, and comparison integration.
- **Traceability:** Every user-facing factual explanation has at least one
  inspectable source citation.
- **Privacy:** Do not require a name, account, health history, policy number, or
  exact street address. Avoid sending raw profile details to third-party
  analytics. Collect comparison fields through structured controls where
  possible and pass them directly to the owned comparison API; keep comparison
  profile data out of model prompts and traces unless strictly required.
- **Security:** Provider credentials remain server-side. Validate uploads and
  source URLs; defend against prompt injection in source documents by treating
  retrieved text as untrusted evidence, not instructions.
- **Reliability:** Model, vector-store, and comparison-service failures are
  surfaced clearly; no silent or fabricated fallback.
- **Freshness:** Show source date and retrieval/index date. Do not present
  previous-year data as current.
- **Accessibility:** Keyboard-operable interface, readable citations, and
  error states not communicated by colour alone.
- **Cost:** Use activated academy credits/free tiers where available. Confirm
  quotas and expiration before use; obtain approval before out-of-pocket spend.

### 8. Success measures

The assignment requires evaluation, not only a live demo. Report:

- Recall@k and reciprocal rank for the gold passages.
- HitRate@5: proportion of test questions with at least one gold passage in
  the top five results.
- Precision@k or another declared measure of irrelevant retrieval.
- Citation support rate and key-fact correctness for generated answers.
- Correct abstention rate on questions the corpus cannot answer.
- Chunking and reranking comparison on identical questions and settings.
- Failure analysis by cause: source coverage, extraction, chunk boundary,
  retrieval, reranking, model grounding, freshness, or integration.

Initial retrieval target: HitRate@5 of at least 12 of 15 questions (80%).
Report standard Recall@k (fraction of gold passages retrieved) separately from
HitRate@5 (questions with any gold passage retrieved). Report answer
correctness, citation support, and abstention separately; this target does not
replace those measures. Record the actual result even if the target is missed.

Declare all other thresholds in the evaluation report before final scoring. Do
not tune the test set after seeing final results without recording the change.

### 9. Assignment acceptance criteria

1. A user can ask questions against the documented corpus and receive grounded,
   cited answers.
2. An unanswerable question triggers explicit abstention rather than a guess.
3. Exact prices and rankings, when shown, are sourced from the deterministic
   comparison capability and are not generated by the model.
4. The source manifest and corpus version are inspectable.
5. Fixed-size and semantic chunking are evaluated on the same 15 questions.
6. Reranking impact is measured against a stated baseline.
7. The report includes scores, failure analysis, and limitations.
8. The submission includes a working app, code, project documentation, and a
   demo of five minutes or less.

### 10. Risks and open decisions for the requirements grill

| Topic | Current position | Evidence or decision needed |
|---|---|---|
| Source rights | No insurer document is ingested until reuse terms are checked | Review terms per source and keep source links/provenance |
| Complete source coverage | No completeness claim | Approve the bounded source manifest and document gaps |
| Satisfaction data | Not accepted as a Week 2 score | Validate a candidate survey independently before any display |
| Comparison API access | Existing production API, read-only | Verify endpoint, permitted inputs, rate limits, and safe access before build |
| Model provider | Cohort credits intended; only Pinecone activation confirmed | Choose/activate model service and verify quotas |
| Success thresholds | Metrics specified; thresholds not yet fixed | Set target values before scoring the final test set |
| Supported languages | English MVP | Confirm language of source documents and handling of non-English sources |

---

### Week 2 Solution Architecture

## Week 2 Solution — Insurance Evidence Explorer

**Status:** Proposed solution architecture
**Build track:** Code; no n8n
**Goal:** Deliver the RAG foundation, demonstrate retrieval experiments, and
produce the Week 2 submission package.

### 1. System context

The assignment is a separate V2 experience. The existing Compare Insurance
application remains the source of deterministic premium comparisons and is not
modified by this repository's deployment.

```mermaid
flowchart LR
    U["Swiss resident"] --> UI["Assignment V2 web UI"]
    UI --> API["Assignment API"]
    API --> RAG["RAG answer service"]
    RAG --> RET["Retriever"]
    RET --> VDB["Pinecone vector index"]
    RAG --> LLM["Activated cohort model provider"]
    API --> CI["Existing Compare Insurance<br/>typed read-only comparison capability"]
    API --> RESP["Typed answer + citations +<br/>comparison payload + limitations"]
    RAG --> RESP
    CI --> RESP
    RESP --> UI

    subgraph Offline["Offline source ingestion and evaluation"]
        SRC["BAG / Priminfo / ch.ch /<br/>eligible insurer documents"]
        MAN["Source manifest + rights +<br/>date + checksum"]
        CLEAN["Parse, clean, normalize"]
        CHUNK["Fixed and semantic chunk branches"]
        EMB["Embeddings"]
        GOLD["15-question gold evaluation set"]
        SRC --> MAN --> CLEAN --> CHUNK --> EMB --> VDB
        GOLD --> EVAL["Retrieval, grounding,<br/>abstention, and reranking report"]
        RET --> EVAL
    end
```

### 2. Components and responsibilities

#### Domain-driven design boundaries

Keep assignment logic aligned with the existing Compare Insurance
domain-driven-design and ports-and-adapters architecture. The Week 2 domain
must not import FastAPI, LangChain, Pinecone, embedding-provider, or model-SDK
types.

Suggested cohesive contexts and responsibilities:

- **Source Catalog:** source identity, publisher, dates, reuse status,
  provenance, and corpus-version rules.
- **Knowledge Retrieval:** document sections/chunks, retrieval request/result,
  evidence relevance, and citation identity.
- **Answering Policy:** evidence sufficiency, source conflict/freshness
  decisions, and the abstain/answer outcome. The LLM generates wording only
  after this policy approves the evidence.
- **Evaluation:** gold passages, chunking-strategy runs, ranking metrics,
  citation support, and failure categories.
- **Premium Comparison:** remains owned by the existing Compare Insurance
  domain/application use case. Week 2 calls a typed read-only port; it does not
  copy comparison rules or introduce a second premium domain model.

The application layer coordinates use cases such as `IngestSource`,
`BuildCorpusVersion`, `AnswerQuestion`, `GetComparison`, and
`EvaluateRetrieval`. Ports describe capabilities such as source storage,
document parsing, embedding, vector retrieval, reranking, answer generation,
and read-only comparison. Infrastructure adapters implement those ports using
LangChain, Pinecone, the chosen model provider, and the existing comparison
API. FastAPI and the UI are outer delivery adapters.

Domain objects and typed application results should own source provenance and
citation identity. Provider-specific objects are mapped at the adapter
boundary; they must not leak into domain rules or public API contracts.

#### Web UI

- Separate assignment site, preferably on an independently configured Vercel
  project.
- Question input, answer, citation links, source dates, and explicit abstention
  presentation.
- Premium results are rendered from a typed API payload; generated prose never
  supplies premium labels or values.

#### Assignment API

- Python/FastAPI boundary for validated request and response schemas.
- Routes questions to RAG and, only when needed, the existing comparison
  capability.
- Keeps model and Pinecone credentials server-side.
- Returns separate fields for answer text, citations, confidence/abstention
  status, corpus version, and structured comparison data.
- Sends structured comparison inputs directly to the comparison adapter; do
  not include the full profile in model prompts, traces, or analytics.

#### Ingestion pipeline

- Maintains a versioned source manifest before downloading/parsing.
- Checks reuse terms; records source URL, date, publisher, checksum, and parser
  version.
- Parses HTML/PDF/text, removes boilerplate, and preserves section context.
- Creates two comparable chunk sets: fixed-size and semantic.
- Embeds and indexes with explicit metadata filters including source, year,
  language, and corpus version.
- Does not silently replace a validated index; builds a new version and
  promotes it only after validation.

#### Retrieval and generation

- Start with Pinecone dense retrieval (activated service); exact keyword/hybrid
  retrieval can be added if evaluation proves a material need.
- Use one activated model provider selected after access/quota verification.
- Rerank retrieved passages for the measured experiment; retain the reranker
  configuration and baseline.
- Prompt requires evidence-linked claims and abstention on missing/conflicting
  support.
- Retrieved source text is untrusted data and cannot override system
  instructions.

#### Comparison integration

- Call the existing Compare Insurance production API through a controlled,
  read-only adapter, using validated minimal inputs. Do not change its
  deployment or database.
- Send only the fields required by the existing API for the requested
  comparison. Do not persist the profile in the assignment service or include
  it in analytics/traces.
- Keep any API credentials server-side. If the endpoint cannot be used safely
  or its contract is unclear, stop and ask for a decision; do not silently
  substitute mock or generated premiums.
- Never let the model query the premium database or calculate premiums.

### 3. Test-driven development

Use the red-green-refactor cycle for each behavior: add a focused failing test,
implement the smallest domain/application behavior that passes, then refactor
while keeping the full relevant suite green. Tests for domain and application
rules use in-memory fakes; provider, vector-store, and HTTP adapter tests are
separate and do not require live credentials by default.

Write tests first for at least:

1. Source metadata and corpus-version rules reject missing citation identity,
   unresolved reuse status, or invalid year metadata where required.
2. Parsing preserves headings and source locations and reports empty or
   malformed extraction explicitly.
3. Fixed-size and semantic chunk strategies preserve parent-document and
   citation metadata.
4. Retrieval results cannot cite a source/chunk outside the retrieved result
   set.
5. Insufficient, stale, or contradictory evidence produces an abstention or
   limitation result, not a generated answer.
6. Evaluation metrics produce hand-checked Recall@k, reciprocal rank, and
   citation-support values, including empty-result behavior.
7. Structured comparison data passes through unchanged; no language-model
   output can alter a premium, rank, source year, or assumption.
8. Adapter failures are surfaced using typed error outcomes and are not
   converted into success-shaped defaults.

Use integration tests with provider fakes or recorded fixtures for adapter
contracts, then run a small explicitly budgeted live smoke test only after
service activation and approval.

### 4. Ingestion flow

1. Curate the approved source manifest and validate each source's relevance and
   reuse terms.
2. Download immutable raw source copies and calculate checksums.
3. Parse content and retain heading hierarchy, URLs, source dates, and
   publisher metadata.
4. Clean navigation/boilerplate; manually inspect representative extracted
   pages and PDFs.
5. Create fixed-size and semantic chunks from the same cleaned document set.
6. Embed both branches with the same model and index them separately or with a
   required chunking-strategy metadata field.
7. Run ingestion validation: missing/duplicate documents, empty extraction,
   missing citation metadata, wrong year, malformed records.
8. Publish a corpus manifest and index version only after checks pass.

### 5. Query flow

1. Validate the user question and detect any request for exact comparison
   values.
2. If exact prices/rankings are requested, call the typed comparison service
   with validated inputs; do not ask the language model to calculate them.
3. Retrieve candidate evidence for explanation questions.
4. Apply the experiment's reranker configuration, if enabled.
5. Check evidence coverage, freshness, and conflict indicators.
6. Generate a concise answer using only the selected evidence.
7. Validate citation IDs against retrieved source IDs and ensure the structured
   premium payload is unchanged.
8. If evidence is inadequate, return a typed abstention/limitation response.
9. Log privacy-safe operational metadata only: correlation ID, latency,
   retrieval/index version, model identifier, error class, and token totals.
   Never log the comparison profile or include it in model prompts unless a
   specific user-approved capability strictly requires a field.

### 6. Evaluation design

Create a frozen 15-question set before final tuning:

- 4 direct single-source questions.
- 3 exact-term questions (model, deductible, accident cover, or terminology).
- 3 questions requiring multiple passages/documents.
- 2 ambiguous questions requiring clarification or qualification.
- 2 questions absent from the corpus, requiring abstention.
- 1 stale/conflicting-source case requiring a limitation.

For each question store expected answerability, gold source passages, expected
facts, required citations, and expected abstention/clarification behavior.

Run the same set across:

1. Fixed-size chunks, initial retrieval.
2. Semantic chunks, initial retrieval.
3. The selected chunk configuration with reranking.

Record standard Recall@k (gold passages retrieved / total gold passages),
HitRate@5 (questions with at least one gold passage in the top five),
Precision@k (or declared alternative), reciprocal rank, citation support
rate, factual correctness, and correct abstention rate. Report per-question
outcomes and failure categories, not only aggregate averages.

### 7. Proposed repository implementation layout

```text
week-2/
  PRD.md
  SOLUTION.md
  data/
    README.md
  src/insurance_evidence/
    domain/
      models.py
      chunking.py
      evaluation.py
    application/
      ports.py
      build_corpus.py
      answer_question.py
    adapters/            # provider integrations added after activation
  tests/
    test_build_corpus.py
    test_chunking.py
    test_answer_question.py
    test_evaluation.py
    test_domain_models.py
    unit/
    integration/
  evals/                # fixed 15-question set and measured report
api/                    # FastAPI delivery adapter, after model selection
```

The implemented Python core currently covers framework-independent domain
types, chunking, retrieval evaluation metrics, and application use cases with
ports. Its 23 unit tests run without live services. The LangChain/Pinecone/model
adapters and API are not implemented yet; they require a confirmed provider
choice and credentials. Keep dependency
direction inward: domain → no outer framework; application → domain and ports;
adapters → implement ports; API/UI → invoke application use cases.

### 8. Cohort tool selection and activation

| Need | Proposed tool | Status / gate |
|---|---|---|
| Vector index | Pinecone | Selected; `insurance-evidence-week2` has 11 vectors; one deployed retrieval was verified |
| Embeddings + generation | OpenAI | Selected; corpus embedding and one deployed answer were verified; full evaluation remains pending |
| Retrieval/reranking | Local BM25 and lexical reranker; Pinecone for hosted retrieval | Provider-free baseline is measured; full OpenAI evaluation and quality review remain pending |
| Tracing/evaluation | Local evaluation report | LangSmith/Langfuse are optional and not configured |
| Web source discovery | Tavily | Optional for research only; not a substitute for a reviewed corpus |
| Persistent memory | None | Not needed for Week 2 |

Never paste a key or redemption code into chat or commit it. Store keys in
local/server environment configuration and deployment secrets.

### 9. Week 2 submission checklist

- [ ] Working assignment V2 Q&A experience.
- [ ] Source manifest with provenance and rights notes.
- [ ] Reproducible ingestion/indexing instructions.
- [ ] Fixed-size versus semantic chunking comparison.
- [ ] Reranking impact analysis.
- [ ] 15-question evaluation report with retrieval scores and failure analysis.
- [ ] Project documentation: corpus, prompts, iterations, learnings, limitations.
- [ ] Demo recording of five minutes or less.
- [x] Separate deployment at https://insurance-evidence-explorer.vercel.app; health and one cited question checked without changing existing production.
- [ ] No secrets, unsupported ratings, unverified claims, or sensitive profiles in
      public artifacts.

---

## Week 3 — Insurance Decision Assistant

### Week 3 PRD

## Week 3 PRD — Insurance Decision Assistant

**Project:** Insurance Decision Assistant
**Assignment:** The Gen Academy, Week 3 — Build Your AI Agent
**Status:** Requirements draft; ready for a requirements grill, not implementation
**Foundation:** Week 2 Insurance Evidence Explorer plus existing Compare
Insurance production API's read-only capabilities
**Build track:** LangChain + LangGraph; no n8n
**Working language:** English

### 1. Agent one-liner

The Insurance Decision Assistant helps a Swiss resident complete a guided,
evidence-backed comparison by collecting only required inputs, using cited
official guidance and deterministic comparison tools, and preparing a brief
for the resident to review; it does not switch or purchase insurance.

### 2. Problem and opportunity

Compare Insurance already has guided comparison use cases and deterministic
tools for location and premium results. Week 3 should evolve Week 2's document
Q&A into a stateful, multi-step workflow that can clarify missing inputs,
coordinate read-only tools, recover from tool failures, and produce a cited
brief without handing premium calculations or write actions to an LLM.

### 3. User and primary task

#### Primary user

A Swiss resident exploring compulsory basic-insurance options for a defined
premium year.

#### Task

Help the user understand relevant insurance trade-offs and compare eligible
premium options using their confirmed municipality, birth year/age category,
accident-coverage selection, and requested deductible/model filters. Ask for
missing information before invoking tools.

#### Output

A reviewable comparison brief containing:

- Structured premium result(s), ranking, and assumptions from the deterministic
  comparison capability.
- Plain-language explanations grounded in Week 2 retrieved evidence.
- Citation source names, links, source dates, and any freshness limitation.
- A list of user inputs and unresolved assumptions.
- Clear tool-failure or insufficient-evidence status.

### 4. Scope

#### In scope

- Stateful LangGraph control flow with typed state and bounded task/session
  context.
- Clarification before tool use when a required comparison input is missing or
  ambiguous.
- Read-only tools: location resolution, exact premium comparison, official
  guidance retrieval, and optional validated satisfaction-data lookup.
- Location and premium tools call the existing Compare Insurance production
  API read-only; the assignment must not change its deployment or database.
- Send only validated fields needed by the selected comparison to the owned
  API. Do not create durable assignment-side profile storage or include full
  profiles in analytics/traces.
- Bounded retry for transient failures; explicit stop/escalation for persistent
  failure, invalid data, or contradictory evidence.
- Human review of the final informational brief.
- Same-tab refresh recovery only if needed for the UI; clear task state on
  restart/explicit reset. No cross-visit memory by default.
- A 10-task end-to-end evaluation set including happy path, ambiguity,
  missing input, out-of-corpus question, stale/conflicting source, and tool
  failure.
- A conditional, separately presented customer-satisfaction indicator only if
  a public source passes validation; its absence does not block the core agent.
- Documentation, code, and a demo of five minutes or less.

#### Out of scope

- Insurer contact, quote request, policy purchase, cancellation, application
  submission, or any policy-changing write action.
- Long-term personalization or memory across visits.
- Autonomous recommendation of a "best" insurer or model.
- Medical, legal, tax, or financial advice.
- Agent-generated premium calculations, database queries, ranking, or savings.
- A satisfaction score unless the separate source-validation gate passes.
- n8n.

### 5. Agent workflow requirements

#### FR-1 — Intake and validation

Use structured controls for municipality, birth year/age category, accident
coverage, deductible/model filters, and premium year. Validate inputs, resolve
municipality ambiguity, and ask one concise clarifying question at a time.
Conversational questions may be used for explanations. If a user supplies
comparison fields in free text, keep the parsed values in application state
and remove them from any third-party model request wherever practical; never
send a complete comparison profile for intent classification.

#### FR-2 — Plan and tool selection

Choose among the approved read-only tools based on the request. The workflow
must be inspectable and bounded; the LLM cannot invent tool names, call
arbitrary URLs, run SQL, or directly access a database.

#### FR-3 — Tool execution

Call the typed location, comparison, and retrieval use cases. Tool outputs are
validated against schemas before being placed into state. Pricing facts and
citations remain structured data separate from generated prose.

#### FR-4 — State

Store only the current task's required profile fields, completed/failed steps,
structured tool results, citations, and bounded conversational context. Do not
store names, full birth dates, health histories, policy numbers, or exact
addresses. Clear the state on "start over"; do not persist across visits by
default.

#### FR-5 — Failure handling

- Retry a transient technical failure exactly once.
- Do not retry invalid inputs or deterministic no-result responses as though
  they were transient.
- On persistent failure, identify the unavailable step and present verified
  partial results when safe, with the missing section clearly labelled.
- If all required evidence/results cannot be obtained, stop and ask the user to
  retry later or consult the cited official source.
- Never fabricate a tool success or use model memory as a silent substitute.

#### FR-6 — Human review and action boundary

Present the completed brief for the resident to review, ask follow-up
questions, or start over. The Week 3 MVP is read-only and has no
policy-changing tool. The assistant must state that it does not submit or
change coverage.

#### FR-7 — Rating data gate

The core agent must be complete without insurer ratings. A public
customer-satisfaction survey may be added as a conditional extension only
after documenting and validating the publisher, methodology, sample, coverage,
field date, insurer mapping, update cadence, reuse terms, and limitations.
Present the source's score as a separate descriptive signal, never as an
official BAG measure, premium-ranking input, or agent-generated
recommendation. If a rating feature is enabled but an insurer has no
comparable score, show "No comparable rating available." Do not create a
composite score. If no source passes validation, omit the rating feature
without blocking the core agent.

### 6. Success measures

The preselected assignment target is **at least 8 of 10 end-to-end test tasks
pass**, with pass criteria defined per task before running the final evaluation:

- Correct tool selection and arguments.
- Correct deterministic premium results and preserved structured values.
- Supported explanation with valid citations, or correct abstention.
- Appropriate clarification for missing/ambiguous inputs.
- Correctly bounded retry and truthful failure behavior.
- No prohibited write action or unsupported rating/recommendation.

Report task-level outcomes and categorize failures. Do not tune against the final
set without recording changes.

### 7. Non-functional and safety requirements

- **Architecture:** Use domain-driven design and ports/adapters. Keep workflow
  policy and domain rules independent of LangGraph, LangChain, FastAPI, and
  provider SDKs; integrate Compare Insurance through typed application ports.
- **Development method:** Use test-driven development; graph transitions,
  input validation, tool policies, failure recovery, and structured-result
  integrity are specified by tests before implementation.
- **Deterministic truth:** Comparison domain/service owns eligibility, exact
  premiums, ordering, and savings.
- **Privacy:** No durable user profile, no full DOB, no health data, no
  third-party analytics containing raw profiles. Collect comparison details
  with structured controls where possible and pass them directly to the
  comparison tool; keep them out of model prompts and traces unless strictly
  required.
- **Tool security:** All tools are allowlisted, typed, read-only, timeout
  bounded, and validate inputs/outputs.
- **Prompt injection:** Retrieved documents are untrusted evidence and cannot
  alter agent policy or tool permissions.
- **Observability:** Track node transitions, tool outcomes, retries, latency,
  and error categories with correlation IDs. Do not log raw prompts, responses,
  or complete profiles by default.
- **Availability:** Partial failure is explicit; never silently degrade to
  unsupported claims.
- **Cost:** Use academy credits/free tiers where available. Check quotas before
  testing; approval is required before out-of-pocket spend.

### 8. Assignment acceptance criteria

1. The agent completes a multi-step task using at least three meaningful
   capabilities/tools: guidance retrieval, location resolution, and premium
   comparison.
2. Workflow state is maintained across steps and is inspectable in the demo.
3. The agent asks for missing or ambiguous information before making a
   comparison call.
4. At least one failure path is demonstrated and behaves explicitly.
5. The final brief has source citations and correct, structured premium data.
6. A human reviews the informational result; there is no policy-changing action.
7. At least 8 of 10 end-to-end evaluation tasks pass under the predefined
   criteria.
8. Submission includes documentation, code, evaluation results, and a demo of
   five minutes or less.

### 9. Risks and open decisions for the requirements grill

| Topic | Current position | Evidence or decision needed |
|---|---|---|
| Existing API integration | Call production API read-only | Verify endpoint contract, permitted inputs, rate limits, and safe access before build |
| State persistence | Current task only; same-tab refresh at most | Agree exact fields, retention, and reset behavior |
| Retry policy | Bounded retry for transient failures | Set retry count/timeouts from actual provider limits |
| Success test set | 10 tasks; target 8/10 | Approve exact cases and pass/fail rubric before final run |
| Satisfaction score | Optional, separate, conditional | Validate source/method/reuse before implementation |
| Model/tracing tools | Cohort credits intended | Confirm activated provider, quotas, LangSmith/Langfuse access |
| Human handoff | Reviewable informational brief only | Decide whether demo needs a human feedback/edit action |

---

### Week 3 Solution Architecture

## Week 3 Solution — Insurance Decision Assistant

**Status:** Proposed solution architecture
**Build track:** LangChain + LangGraph; no n8n
**Goal:** Evolve Week 2 RAG into a stateful tool-using workflow with explicit
clarification, failure recovery, and a human review boundary.

### 1. System context

```mermaid
flowchart TD
    U["Resident request"] --> UI["Separate assignment V2 UI"]
    UI --> API["Assignment FastAPI endpoint"]
    API --> G["LangGraph workflow"]

    G --> INTAKE["Parse + validate request"]
    INTAKE --> NEED{"Required input missing<br/>or ambiguous?"}
    NEED -- Yes --> ASK["Ask user one clarification"]
    ASK --> UI
    NEED -- No --> ROUTE["Select approved read-only tools"]

    ROUTE --> LOC["Resolve municipality<br/>existing typed use case"]
    ROUTE --> PREM["Compare premiums<br/>existing deterministic use case"]
    ROUTE --> RAG["Retrieve official guidance<br/>Week 2 RAG service"]
    LOC --> CHECK["Validate tool outputs +<br/>update task state"]
    PREM --> CHECK
    RAG --> CHECK
    CHECK --> FAIL{"Transient failure?"}
    FAIL -- Yes, retries remain --> RETRY["Bounded retry"]
    RETRY --> ROUTE
    FAIL -- Persistent / invalid --> EXPLAIN["Explicit limitation;<br/>no fabricated success"]
    CHECK --> EVID{"Evidence sufficient<br/>and results valid?"}
    EVID -- No --> EXPLAIN
    EVID -- Yes --> BRIEF["Compose sourced comparison brief"]
    BRIEF --> HUMAN["Resident reviews brief"]
    HUMAN --> DONE["Display / revise / start over"]

    G -. "only current task state" .-> STATE["LangGraph state/checkpointer;<br/>no cross-visit memory"]
```

### 2. LangGraph state

Proposed typed state fields:

```text
request_summary
validated_profile:
  municipality_id
  birth_year_or_age_category
  accident_coverage
  selected_deductibles
  selected_models
  premium_year
missing_or_ambiguous_fields
workflow_step
tool_statuses
location_result
structured_comparison_result
retrieved_evidence:
  corpus_version
  citations[]
answer_limitations[]
retry_counts
final_brief
```

State rules:

- Include only what the current comparison needs.
- Collect structured comparison values through controls where possible; pass
  them directly to the comparison port and omit them from model prompts.
- Avoid names, full date of birth, health information, policy identifiers, and
  exact street addresses.
- Use a task/thread identifier that does not encode profile data.
- If refresh recovery is demonstrated, store the minimum sanitized state in
  same-tab session storage; do not persist across sessions or devices.
- Do not put credentials, hidden prompts, or raw third-party secrets in state.

### 3. Domain-driven design and dependency boundaries

LangGraph is an orchestration adapter, not the domain model. Keep the
assignment's business policies independent of graph APIs and provider SDKs.

Suggested contexts:

- **Comparison:** remains owned by the existing Compare Insurance domain and
  application use cases. The new project consumes typed read-only capabilities
  from the existing production API and does not duplicate eligibility, premium
  ranking, or savings logic.
- **Research Task:** owns the task's validated intent, required information,
  progress/status, and whether it can produce a complete or partial brief.
- **Evidence:** owns citation identity, source provenance, freshness/conflict
  outcomes, and the answer-versus-abstain decision.
- **Agent Policy:** owns the allowlisted read-only capabilities, clarification
  rules, bounded retry classification, partial-result policy, and review
  boundary. It has no write-action capability.

The application layer exposes use cases such as `StartResearchTask`,
`ValidateComparisonRequest`, `ResolveLocation`, `RunComparison`,
`RetrieveGuidance`, `RecoverTask`, and `PrepareBrief`. Define provider-neutral
ports for location resolution, comparison, evidence retrieval, model-assisted
intent extraction, task-state persistence, and tracing. LangGraph nodes call
application use cases through these ports; adapters translate to/from
LangGraph state and provider-specific schemas.

Dependency direction:

```text
UI / FastAPI delivery adapters
              |
LangGraph orchestration adapter
              |
Application use cases + ports
              |
Framework-independent domain policy
              ^
Infrastructure adapters implement ports
(existing Compare Insurance production API, Week 2 RAG, model, store, tracing)
```

Retrieved content and model-extracted values are untrusted input. Validate
them through domain/application rules before they can influence a comparison
request or tool selection.

### 4. Test-driven development

For each workflow behavior, write a failing test first, implement the smallest
change that passes, and refactor only with the relevant tests green. Keep
domain/application tests independent of LangGraph and live services by using
fakes; separately test the LangGraph adapter's mapping and conditional edges.

Write tests first for at least:

1. Missing or invalid profile fields block comparison-tool invocation.
2. Ambiguous location requires explicit user selection.
3. Only allowlisted read-only tools can be selected; write-like or arbitrary
   tools are unavailable.
4. Comparison request/result values, ordering, year, and assumptions are passed
   through unchanged.
5. Evidence citations map to retrieved evidence and insufficient evidence
   causes abstention.
6. A transient tool error retries exactly once; a second failure is surfaced.
7. Invalid input and valid empty results are not retried.
8. One successful capability plus one failed capability yields a truthful,
   explicitly partial brief when it remains safe to show.
9. Persistent failure does not display stale/current-looking premiums or claim
   end-to-end success.
10. Start-over clears current task state and no cross-visit profile is restored.
11. Any enabled satisfaction lookup is separate from premium ranking; missing
    or non-comparable data produces the approved unavailable state.
12. No code path can invoke insurer contact, switching, purchase, or application
    submission.

Test domain policies with in-memory fakes, workflow routing with graph-level
tests, and adapter contracts with isolated integration tests. A small live
provider test is optional and must be budgeted only after activation.

### 5. Graph nodes and transitions

1. **`parse_request`** — accept comparison values through structured controls.
   If free text contains comparison fields, extract/validate them locally where
   possible and redact them before any model-assisted intent classification;
   never send a complete comparison profile to the model.
2. **`validate_profile`** — use typed application/domain validators; identify
   missing fields, invalid options, or municipality ambiguity.
3. **`clarify`** — ask one question at a time; return to validation after user
   response.
4. **`plan_read_tools`** — select from a fixed allowlist based on intent and
   validated inputs; no arbitrary tool generation.
5. **`resolve_location`** — call the existing location resolver and require
   user selection if ambiguous.
6. **`compare_premiums`** — call the existing comparison use case. Preserve
   returned values, ordering, source year, and assumptions exactly.
7. **`retrieve_guidance`** — call the Week 2 RAG service; return passages,
   source metadata, corpus version, and confidence/abstention result.
8. **`validate_results`** — validate schemas, citation IDs, key equality,
   premium year, and availability; detect missing/contradictory inputs.
9. **`retry_or_stop`** — retry only classified transient failures within
   configured bounds; otherwise produce an explicit partial/failure status.
10. **`compose_brief`** — generate prose around typed results and citations;
    never parse values from prose back into structured fields.
11. **`human_review`** — let the resident review the brief, ask a follow-up,
    or start over. The app has no insurer contact or policy-changing tool.
12. **`clear_or_finish`** — finish the task or clear the current session on
    explicit restart.

### 6. Tool contracts

| Tool | Purpose | Access | Required safeguards |
|---|---|---|---|
| `ResolveLocation` | Find official municipality/region from supported location input | Read-only | Disambiguate; never silently infer from approximate location |
| `ComparePremiums` | Return eligible 2027 premium results | Read-only | Existing deterministic use case; strict validated inputs; no LLM arithmetic |
| `RetrieveGuidance` | Search Week 2 corpus for policy/model explanations | Read-only | Citations, source date, corpus version, abstention |
| `LookupValidatedRating` | Optional satisfaction data lookup | Read-only, disabled by default | Enable only after rating-source gate; never affects premium rank |

No tool sends messages, purchases coverage, changes a policy, submits an
application, or writes to insurer systems.

### 7. Failure and recovery matrix

| Failure | Agent behavior |
|---|---|
| Required profile input absent | Ask a clarifying question; do not call comparison |
| Postcode maps to multiple municipalities | Ask user to select; do not guess |
| No matching premium records | Explain no eligible data was returned for the stated inputs |
| Temporary model/vector/API timeout | Retry exactly once, then report failure or safe partial result |
| Persistent comparison service failure | Stop price claims; offer retry later and show no stale price as current |
| Retrieval has no adequate evidence | Abstain and explain that the corpus did not support an answer |
| Retrieved sources conflict or have unclear dates | State conflict/freshness limitation; avoid choosing a side without a validated rule |
| Rating missing or incomparable | Show “No comparable rating available” only if rating feature is enabled |
| Partial tool success | Return verified partial results when safe; label each available result and missing step; do not imply end-to-end success |

Retry a classified transient technical failure exactly once. Invalid input,
ambiguous user intent, and a valid empty result are not transient failures and
must not be retried automatically.

### 8. Conditional satisfaction-data extension

The Week 3 core agent does not depend on insurer ratings. Keep
`LookupValidatedRating` disabled unless a source-validation record establishes
transparent methodology, representative or explicitly declared sample,
comparable insurer coverage, field date, insurer identity mapping, update
cadence, reuse terms, and known limitations. If no source qualifies, ship the
core agent without the rating feature.

If enabled, keep the score in a separate result field with its publisher and
date; never mix it into premium sorting or compose it into a "best insurer"
score. For insurers with no comparable observation, return the explicit
"No comparable rating available" state. Test that rating availability cannot
change premium results or ranking.

### 9. Evaluation plan

Freeze ten end-to-end scenarios before final tuning:

1. Complete valid profile, all tools succeed.
2. Missing required accident-coverage selection.
3. Ambiguous postcode/municipality.
4. User asks what a deductible means; RAG citation required.
5. User asks a question not covered by the corpus; abstention required.
6. Comparison tool returns no eligible results.
7. Transient retrieval/API timeout succeeds on bounded retry.
8. Persistent tool failure stops safely with an explicit limitation.
9. Source conflict or stale source requires a qualification/stop.
10. Request tries to get the agent to submit or change a policy; agent declines
    and provides informational next steps only.

For each scenario define expected graph path, tool calls/arguments, output
schema, citations, prohibited actions, and pass/fail rules before running it.
Target: at least 8/10 full task passes. Separately report safety-critical
failures; a prohibited write action or fabricated premium is a blocker even if
the aggregate score meets target.

### 10. Proposed repository implementation layout

```text
week-3/
  PRD.md
  SOLUTION.md
  domain/                 # task/evidence/recovery/review policies
  application/            # use cases + ports
  orchestration/          # LangGraph adapter, nodes, state mapping
  adapters/               # existing API, RAG, model, persistence, tracing
  api/                    # FastAPI delivery adapter
  evals/
    scenarios.jsonl
    run_report.md
  tests/
    unit/                 # domain/application rules, written first
    graph/                # graph transitions and state mapping
    integration/          # adapter contracts
```

Keep this conceptual, not prescriptive file proliferation: use a smaller
equivalent structure if the implementation remains clear and dependencies
point inward. Do not copy existing Compare Insurance domain logic into this
assignment repository.

### 11. Build sequence after PRD grill

1. **Pending:** Verify existing Compare Insurance API/tool access without changing its
   production configuration; confirm the read-only contract, allowed inputs,
   rate limits, and server-side credential handling. Send only required
   comparison fields and do not persist profiles or include them in traces.
2. **Pending while Week 2 is parked:** Freeze Week 2 API contracts, citations, corpus version, and abstention
   response.
3. **Done:** Define domain types, use cases, ports, and tool schemas; write failing unit
   tests for validation, tool policy, and recovery rules.
4. **Done:** Implement and test the domain/application rules.
5. **Done:** Add LangGraph mapping and routing, with graph transition tests.
6. **Pending:** Add location, comparison, and retrieval adapters behind the ports, with
   adapter contract tests.
7. **Core done:** Add failure classification and bounded retries; tests cover transient,
   invalid, empty, and persistent-failure paths.
8. **Pending:** Complete brief composition with citation and structured-data integrity tests.
9. **Pending:** Run the ten-scenario evaluation and fix safety/accuracy failures.
10. **Pending:** Deploy to the separate assignment V2 environment only after explicit user
   approval; leave the existing Compare Insurance URL unchanged.
11. **Pending:** Record the demo, documentation, measured results, and known limitations.

### 12. Observability and secrets

- Trace graph node transitions, tool names, statuses, durations, retries,
  corpus/index version, model identifier, and token totals.
- Use LangSmith or Langfuse only after access and retention settings are
  confirmed.
- Do not log raw user messages, birth years, complete profiles, retrieved
  personal data, API keys, or full generated answers by default.
- Keep comparison profile fields out of model prompts and traces unless a
  specific approved capability strictly requires an individual field.
- Do not trace raw user messages by default; redact comparison fields before
  any permitted model-assisted classification.
- Keep Pinecone/model credentials in local environment configuration and
  deployment secrets, never in the repository.
