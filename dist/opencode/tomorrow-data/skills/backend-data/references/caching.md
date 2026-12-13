# Caching

Read before adding a cache (in memory, Redis or Valkey, a CDN, HTTP headers, a framework data cache) or
when stale or inconsistent data shows up after a write.

Sources, read 2026-12-13: RFC 9111 "HTTP Caching" (rfc-editor.org/rfc/rfc9111); AWS Builders' Library
"Caching challenges and strategies" (builder.aws.com, article moved from aws.amazon.com/builders-library);
Redis "Key eviction" (redis.io/docs/latest/develop/reference/eviction/); Next.js "Caching" (lastUpdated
2026-12-03) and "Revalidating" (2026-11-11), Cache Components model. Not sourced (written from experience,
marked inline): TTL jitter, delete-after-commit. `stale-while-revalidate` comes from RFC 5861, not
RFC 9111, and was not re-read.

## 1. Before adding a cache

A cache trades correctness for speed: every cache is a second copy that can be wrong. Add one only when:

- a measurement shows the read is slow or expensive (the `perf` hub measures), and an index or a better
  query does not fix it;
- you can say how stale the data may be (seconds? a minute? never?) and who notices when it is;
- you know how the entry is invalidated or expires.

If the answer to "how stale may it be?" is "never", do not cache it, or cache it inside the transaction's
scope only (request memoisation).

## 2. Patterns

- **Cache-aside** (the default): read the cache, on a miss read the database and fill the cache with a
  TTL. Simple, and the database stays the source of truth.
- **Write path invalidates**: after the transaction commits, delete the key (not update it): a delete
  cannot race a concurrent write into a wrong value the way a set can. Invalidate after commit, never
  before, or a reader refills the old value.
- **TTL on every entry**, even with explicit invalidation: a missed invalidation then heals by itself. Add
  jitter to TTLs so keys filled together do not expire together.
- **Stampede protection**: allow one pending request per uncached key (request coalescing, single-flight);
  it also covers a cold cache after a deploy, flush or scale-out (AWS). Use a soft TTL (refresh) and a hard
  TTL (stop serving): if the source fails, keep serving cached data until the hard TTL (AWS).
- **Negative caching**: cache "not found" and error responses with their own, shorter TTL, so a failing or
  empty source is not hammered; AWS reports incidents where not caching them raised failure rates.
- **Local or external**: an in-memory cache is simple but differs per server and starts cold on deploy; an
  external one (Redis, Memcached) is consistent and survives deploys but is a new availability
  dependency. Load-test with the cache off: if the database falls over, add load shedding or stale
  serving (AWS).
- **Redis eviction**: set `maxmemory` and a `maxmemory-policy`; `allkeys-lru` is the documented default
  choice. `volatile-*` policies behave like `noeviction` when no key has a TTL, so writes start failing.
  Keep caching and persistent keys in separate instances (Redis docs). Watch
  `keyspace_hits / (keyspace_hits + keyspace_misses)` and `evicted_keys`.
- **Keys include everything that changes the answer**: tenant, user or role, locale, API version. A key
  without the tenant id is a data leak between tenants.

## 3. HTTP and CDN (RFC 9111)

- `private`: a shared cache must not store the response (§5.2.2.7). `no-store`: nothing is stored or
  reused (§5.2.2.5). Use them for anything user-specific.
- A shared cache must not reuse a response to a request with `Authorization` unless `public`,
  `must-revalidate` or `s-maxage` allows it (§3.5). `public` on an authenticated response is therefore an
  explicit decision to share it.
- `s-maxage` overrides `max-age` in shared caches, which must not reuse it stale without revalidation
  (§5.2.2.10).
- `Vary` names the request headers that change the response; a stored response is not reused unless they
  match, and `Vary: *` never matches (§4.1).
- Without an explicit lifetime a cache may guess one from `Last-Modified` (§4.2.2): always send one.
- `ETag` or `Last-Modified` for cheap revalidation. Content-hashed assets: `max-age=31536000, immutable`
  (`immutable` is RFC 8246, not re-read). `stale-while-revalidate` is RFC 5861, not re-read.

## 4. Framework data caches (Next.js Cache Components, docs of 2026-12-03)

- `'use cache'` caches an async function or component; arguments and captured values become the cache key,
  so pass the user or tenant id as an argument and never read `cookies()` or `headers()` inside a shared
  entry. Pair every directive with `cacheLife` (the implicit `default` profile is `revalidate` 15 minutes).
- Tag with `cacheTag`, invalidate after the write: `updateTag(tag)` in a Server Action for
  read-your-own-writes, `revalidateTag(tag, 'max')` (stale-while-revalidate) from a Server Action or a
  Route Handler such as a webhook. Prefer tags to `revalidatePath`, which over-invalidates.
- By default the entry lives in the instance's memory, which does not persist across serverless requests;
  `'use cache: remote'` shares it across instances at the price of a round trip (worth it at a high hit
  rate). Apps without `cacheComponents: true` follow the previous model (Caching and Revalidating, previous
  model guide, not re-read).

## 5. Red flags

- A cache added without a measured slowness, a staleness budget, or an invalidation path.
- A cache key without the tenant or user for per-tenant data.
- An invalidation before the database commit.
- Entries without TTL.
- `Cache-Control: public` on an authenticated response.
