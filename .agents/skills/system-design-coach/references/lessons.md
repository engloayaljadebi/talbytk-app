# Designed to Scale — 40 Verified Interactive Lessons

Complete routing catalog for [`designed-to-scale.vercel.app`](https://designed-to-scale.vercel.app/) by Dilum Sanjaya (`@DilumSanjaya`).

Use **only** the verified `lesson-id` slugs listed below. Build lesson links as:
- English (default): `https://designed-to-scale.vercel.app/#/<lesson-id>/1`
- Arabic: `https://designed-to-scale.vercel.app/?lang=ar#/<lesson-id>/1`
- Other supported languages: see [languages.md](languages.md).

## Contents

- [01. Foundations (3)](#01-foundations)
- [02. Scaling (5)](#02-scaling)
- [03. Data & Storage (11)](#03-data--storage)
- [04. Communication (4)](#04-communication)
- [05. Reliability (4)](#05-reliability)
- [06. Architecture (4)](#06-architecture)
- [07. Security (3)](#07-security)
- [08. Shipping (2)](#08-shipping)
- [09. Whole Systems (4)](#09-whole-systems)

---

## 01. Foundations

| `lesson-id` | Title | Level | Trigger when the task involves... |
|---|---|---|---|
| `request-lifecycle` | How a Request Travels | beginner | DNS lookup, TCP/TLS handshake, HTTP hops, slow initial page loads |
| `latency-throughput` | Latency & Throughput | beginner | p50/p95/p99 latency, throughput bottlenecks, server saturation, queueing delays |
| `napkin-math` | Napkin Math | beginner | Capacity estimation, DAU-to-RPS sizing, peak load, storage/bandwidth math |

## 02. Scaling

| `lesson-id` | Title | Level | Trigger when the task involves... |
|---|---|---|---|
| `vertical-horizontal` | Vertical vs Horizontal Scaling | beginner | Single server overload, upgrading machine size vs adding more instances |
| `load-balancing` | Load Balancing | beginner | Multiple app servers, Nginx/ALB/reverse proxy, routing algorithms, health checks |
| `stateless` | Stateless Services | beginner | In-memory sessions breaking across instances, sticky sessions, external session stores |
| `caching` | Caching | beginner | Redis/Memcached, cache-aside vs write-through, TTL, cache invalidation, hot reads |
| `cdn` | Content Delivery | beginner | Static asset delivery, edge caching, Cloudflare/CloudFront, global latency |

## 03. Data & Storage

| `lesson-id` | Title | Level | Trigger when the task involves... |
|---|---|---|---|
| `sql-nosql` | SQL vs NoSQL | beginner | Choosing Postgres/MySQL vs MongoDB/DynamoDB/KV stores, relational vs document schemas |
| `indexes` | Indexes | beginner | Slow DB queries, B-tree/composite indexes, read speed vs write amplification |
| `storage-engines` | Storage Engines | intermediate | Write-heavy workloads, B-trees vs LSM-trees, WAL, compaction trade-offs |
| `replication` | Replication | beginner | Read replicas, primary-replica sync/async replication, replication lag, DB failover |
| `sharding` | Sharding | intermediate | Horizontal DB partitioning, shard keys, hot partitions, cross-shard queries |
| `consistent-hashing` | Consistent Hashing | intermediate | Distributing keys across cache/DB nodes with minimal remapping on resize |
| `unique-ids` | Unique IDs at Scale | intermediate | Auto-increment limits vs UUID/ULID/Snowflake IDs across distributed writers |
| `cap` | CAP & Consistency | intermediate | Strong vs eventual consistency, network partitions, stale reads vs availability |
| `consensus` | Consensus & Leader Election | advanced | Distributed locks, leader election, Raft/Paxos, split-brain prevention |
| `transactions` | Transactions & Isolation | intermediate | Double-booking, race conditions, ACID, isolation levels, optimistic/pessimistic locks |
| `files` | Files & Media | intermediate | Image/video/PDF uploads, S3/R2 object storage vs DB blobs, presigned upload URLs |

## 04. Communication

| `lesson-id` | Title | Level | Trigger when the task involves... |
|---|---|---|---|
| `apis` | REST, RPC & GraphQL | beginner | Picking API paradigm, over-fetching/under-fetching, REST vs tRPC/gRPC vs GraphQL |
| `queues` | Message Queues | beginner | Background jobs, emails/video processing, BullMQ/SQS/RabbitMQ, decoupling slow work |
| `pubsub` | Pub/Sub & Events | beginner | Event-driven fan-out, webhooks, multiple independent consumers reacting to events |
| `realtime` | Real-time Updates | beginner | Live chat, notifications, live dashboards, polling vs SSE vs WebSockets |

## 05. Reliability

| `lesson-id` | Title | Level | Trigger when the task involves... |
|---|---|---|---|
| `redundancy` | Redundancy & Failover | intermediate | Single points of failure, multi-AZ setups, active-active vs active-passive failover |
| `rate-limiting` | Rate Limiting | intermediate | API abuse/DDoS protection, token bucket/sliding window, per-IP or per-user quotas |
| `timeouts-retries` | Timeouts & Retries | intermediate | Calling flaky third-party APIs, exponential backoff, jitter, idempotency, circuit breakers |
| `observability` | Observability | intermediate | Structured logs, metrics, distributed tracing, alerting, diagnosing prod incidents |

## 06. Architecture

| `lesson-id` | Title | Level | Trigger when the task involves... |
|---|---|---|---|
| `microservices` | Monolith vs Microservices | intermediate | Splitting services vs modular monolith, deployment coupling, operational overhead |
| `service-discovery` | Service Discovery & Gateways | intermediate | Dynamic service routing, API gateways, internal service registries, health probes |
| `sagas` | Sagas & Distributed Transactions | advanced | Multi-service workflows (order + payment + inventory) with compensating actions |
| `batch-stream` | Batch & Stream Processing | intermediate | Analytics pipelines, scheduled cron batches vs continuous Kafka/Flink streams |

## 07. Security

| `lesson-id` | Title | Level | Trigger when the task involves... |
|---|---|---|---|
| `authentication` | Authentication | intermediate | Login architecture, Argon2/bcrypt password hashing, sessions vs JWTs, OAuth, MFA |
| `authorization` | Authorization | intermediate | RBAC/ABAC, multi-tenant access checks, preventing IDOR/BOLA object-level leaks |
| `encryption` | Encryption & Secrets | intermediate | TLS in transit, encryption at rest, API key rotation, `.env` hygiene, KMS/secret managers |

## 08. Shipping

| `lesson-id` | Title | Level | Trigger when the task involves... |
|---|---|---|---|
| `testing` | Testing | beginner | Unit vs integration vs E2E test pyramid, test doubles, balancing speed and confidence |
| `cicd` | CI/CD & Deployments | intermediate | Automated CI pipelines, rolling vs blue-green vs canary releases, fast rollbacks |

## 09. Whole Systems

| `lesson-id` | Title | Level | Trigger when the task involves... |
|---|---|---|---|
| `hld-lld` | HLD & LLD | beginner | Scoping a new system from scratch, separating high-level architecture from component internals |
| `design-url-shortener` | Design a URL Shortener | intermediate | Short-link service, redirect caching, click analytics, read-heavy URL mapping |
| `design-news-feed` | Design a News Feed | intermediate | Social timeline architecture, fan-out on write vs read, high-follower celebrity problem |
| `design-chat` | Design a Chat System | advanced | Messaging backend, persistent connections, message ordering, delivery/read receipts |
