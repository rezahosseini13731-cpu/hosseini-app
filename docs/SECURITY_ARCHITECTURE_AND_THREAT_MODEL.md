# HOSSEINI REAL ESTATE — Security Architecture & Threat Model

**Document ID:** HRE-SEC-001  
**Version:** 0.1 — Draft for owner review  
**Prepared:** 2026-12-16  
**Repository:** `rezahosseini13731-cpu/hosseini-app`  
**Working branch:** `work/foundation-hardening`  
**Document type:** Independent security architecture and threat-model baseline  
**Approval state:** DRAFT — not owner-approved as a complete security design  
**Implementation state:** NOT IMPLEMENTED / NOT SECURITY-VERIFIED

> **Critical operating restriction:** The current Flutter prototype is not approved for real customer, owner, property, negotiation, or contact data. This document does not change that restriction. No implementation, migration, configuration change, deployment, or real-data onboarding is authorized by this document.

---

## 1. Purpose

This document establishes a product-specific security baseline for HOSSEINI REAL ESTATE. It identifies the information and systems that must be protected, the trust boundaries and credible threats, the controls that the future architecture must provide, and the evidence required before the product can handle real business data.

It is intended to guide later architecture decisions, implementation plans, code reviews, tests, security reviews, and release gates. It is not a certification, penetration-test report, legal opinion, or claim that controls already exist.

## 2. Scope and product context

### 2.1 Product shape

The intended product is a Flutter mobile application for **Android and iOS**, backed by a server-side application and authoritative server data. Offline operation is required, but the mobile device holds a controlled, encrypted working copy. Synchronization must be explicit, auditable, conflict-aware, and must never silently overwrite authoritative data.

The product includes:
- Property File records and independent sale/rent Offers.
- Canonical Person Profiles, including customers, owners, representatives, guards/caretakers, and other real-world contacts.
- Customer needs and requests, property relationships, visits, Follow-ups, notes, communications, and activity history.
- Property photos and other media.
- Owner-facing HOSSEINI AI assistance.
- A future customer-facing experience using limited, secure, expiring and revocable sharing links.
- A future staff/role model; the first release has one real application user: the owner.

The current repository is an early Flutter UI prototype. Its process-memory data, local file references, and mock interactions are not a secure production architecture.

### 2.2 In scope

This threat model covers:
1. Mobile app, device storage, local database, cache, media and backups.
2. Authentication, account recovery, sessions, trusted devices and authorization.
3. Backend/API, server infrastructure, databases, object/media storage and secrets.
4. Offline editing, synchronization, idempotency, concurrency and conflict resolution.
5. Audit trails, application logs, monitoring and incident response.
6. Customer sharing links and the future customer portal/agent.
7. AI data access, prompt/context construction, tools and external model providers.
8. Build/release pipeline, dependencies, developer access and operational administration.
9. Data retention, export, deletion, backup and recovery.

### 2.3 Out of scope for this draft

- Selection of a specific cloud provider, hosting country/region, database vendor, object-storage provider, identity provider, or AI provider.
- Final legal/privacy compliance assessment for every jurisdiction.
- Final staff role/permission matrix; staff accounts are not in the first-release scope.
- Detailed cryptographic key ceremonies and production infrastructure configuration.
- Approval to implement any of the controls below.

These are explicit design dependencies, not permission to guess.

## 3. Security objectives and non-negotiable principles

The system must preserve:

- **Confidentiality:** only the owner and explicitly authorized future principals can access the information they need.
- **Integrity:** records, ownership relationships, offer terms, histories, approvals and sync state cannot be silently altered or forged.
- **Availability and recoverability:** the owner can regain access and restore business data after device loss, corruption, operator error or infrastructure failure.
- **Accountability:** sensitive actions have attributable, tamper-resistant evidence.
- **Privacy minimization:** collect, store, display, transmit and disclose only what is needed for a defined business purpose.
- **Safe automation:** AI and background automation operate within explicit permissions and cannot independently perform sensitive actions.
- **Fail-closed behavior:** missing identity, invalid session, unknown permission, failed verification, ambiguous sharing scope or uncertain integrity must deny the sensitive action rather than allow it.
- **No silent data loss:** conflict, retry, deletion, restoration and history behavior must be explicit and auditable.
- **Separation of environments:** test/demo data, development credentials and production business data must not be mixed.
- **Security before real data:** no real business information enters the app until the required release gates in this document have passed and the owner explicitly approves onboarding.

## 4. Assets and information classification

| Class | Examples | Minimum handling expectation |
|---|---|---|
| Critical secrets | Password verifiers, TOTP seeds, recovery-code verifiers, signing keys, API credentials, encryption keys, session secrets | Never log or commit; restricted access; managed rotation/revocation; protected backup where recovery requires it |
| Highly sensitive business data | Personal contact details, customer needs/budgets, owner identities, property access details, negotiations, offer prices/terms, private notes, visit records | Encrypted in transit and at rest; strict authorization; audited access/change; minimized disclosure |
| Sensitive media | Property photos/videos, documents, audio, floor plans, location metadata | Protected object access; metadata minimization; retention/deletion policy; no public permanent URLs |
| Security and audit evidence | Login attempts, approvals, permission changes, record changes, sharing events, recovery events | Append-only or tamper-evident storage; restricted read access; redact secrets and unnecessary PII |
| Operational data | Non-sensitive configuration, application health, non-identifying metrics | Access-controlled; avoid embedding secrets or record contents |
| Public information | Deliberately public brand/content approved for publication | Explicit publication approval; no accidental exposure of internal records |

Classification must be applied at field, record, media and event level where different parts of a record have different sensitivity. “Internal” does not mean safe to disclose to an AI provider, customer link, analytics tool or support operator.

## 5. System context and trust boundaries

### 5.1 Logical architecture

```text
Owner
  |
  | device unlock + app authentication + MFA
  v
Flutter app (Android / iOS)
  |-- UI and local authorization-aware presentation
  |-- encrypted local database and protected media cache
  |-- OS-backed key storage
  |-- sync queue / conflict UI
  |-- HOSSEINI AI client (restricted context)
  |
  | TLS-protected authenticated API
  v
Backend/API boundary
  |-- authentication and session validation
  |-- server-side authorization (default deny)
  |-- domain services and validation
  |-- audit and approval enforcement
  |-- idempotency / concurrency / sync services
  |
  +--> authoritative database
  +--> private object/media storage
  +--> encrypted backup and recovery system
  +--> monitoring / security event pipeline
  |
  +--> controlled AI gateway --> approved model provider(s)

Future customer
  |
  | short-lived, revocable capability link
  v
Customer portal/API --> only explicitly shared property/offer fields
                         and narrowly scoped customer-agent context
```

This is a target logical view, not a description of currently deployed infrastructure.

### 5.2 Trust boundaries

1. **Physical device boundary:** device OS, lock state, user profile, other apps, backups, screenshots, clipboard and device compromise.
2. **App-to-server boundary:** all requests are untrusted until authenticated, authorized, validated and replay-protected server-side.
3. **Server internal boundary:** API, application services, database, object storage, audit, backup and admin tooling require separate least-privilege identities.
4. **AI-provider boundary:** prompts, retrieved records, tool calls, attachments, logs and provider retention cross an external trust boundary unless a self-hosted model is selected.
5. **Customer boundary:** a customer link is an intentionally narrow delegation, not an account-wide or office-wide credential.
6. **Build/developer boundary:** source code, CI runners, package registries, signing credentials and developer workstations can affect released software and secrets.
7. **Backup boundary:** backups are another copy of sensitive data and must be protected as strongly as production storage.

No trust boundary may be bypassed by hiding a button in the UI. Authorization must be enforced at the server and, for offline operation, by a carefully constrained local policy.

## 6. Actors and security assumptions

### 6.1 Actors

- **Owner:** sole real application user in the first release; full business access after successful authentication.
- **Future staff member:** not enabled in the first release; future access must be individually granted and least-privilege.
- **Customer/link recipient:** can access only the exact information and actions delegated by a specific active share.
- **AI assistant/agent:** non-human principal with narrowly scoped, explicit permissions; never implicitly equivalent to the owner.
- **Application/backend service:** machine identities with distinct service permissions.
- **Developer/operator/support personnel:** no routine access to real business records; exceptional access must be approved, time-limited, attributable and audited.
- **Attacker:** may have a stolen phone, guessed/reused password, intercepted link, compromised email, malicious app, network position, leaked secret, compromised dependency, or access to a customer recipient's device.

### 6.2 Assumptions requiring validation

- Android and iOS devices may be lost, stolen, rooted/jailbroken, shared, backed up, or infected.
- A correct UI flow does not prove a request is authorized.
- A customer recipient may forward a link or expose it through browser history, screenshots, notifications or messaging backups.
- AI input, retrieved text, uploaded files and tool output may contain malicious or misleading instructions.
- Cloud, provider and developer accounts can be compromised.
- A successful network request may be repeated after timeout; a client may not know whether the first operation committed.
- Encryption does not protect data after a fully compromised, unlocked endpoint has decrypted it.
- Push notifications may be visible on a locked screen and should contain minimal information.

## 7. Threat model

The following is an initial threat register. Likelihood and residual risk must be reassessed against the selected deployment architecture and implementation. No risk is considered closed merely because a control is listed here.

| ID | Threat / abuse case | Potential impact | Required control direction |
|---|---|---|---|
| T-01 | Stolen or unlocked phone exposes local records | Customer/property data disclosure | OS device security guidance; app re-authentication; encrypted local DB/media; OS-backed keys; remote session/device revocation; lock-screen privacy |
| T-02 | Password reuse, phishing, brute force or credential stuffing | Owner account takeover | Strong password verifier; TOTP MFA; rate limits; suspicious-login controls; secure recovery; session revocation |
| T-03 | Theft of TOTP seed or recovery codes | MFA bypass | Encrypted/protected secret storage; one-time recovery codes stored as verifiers; reveal once; regenerate/revoke; audit |
| T-04 | Broken object-level authorization or guessed record IDs | Cross-record disclosure/modification | Server-side authorization on every object/action; default deny; ownership/tenant scope; negative tests |
| T-05 | API endpoint bypasses UI restrictions | Unauthorized sensitive actions | Central policy enforcement; deny-by-default route guards; authorization tests for every endpoint |
| T-06 | Customer share token leaks or is forwarded | Unauthorized property/offer disclosure | High-entropy opaque tokens; store token hashes; expiry/revocation; narrow scope; rate limits; no indexing; no permanent public URLs |
| T-07 | Customer portal exposes unshared fields or neighboring records | Privacy breach | Server-generated share projection/allowlist; record-level and field-level scope; no client-supplied record IDs as authority |
| T-08 | Offline database, media cache or device backup is copied | Bulk data disclosure | Encrypted database and media; keys protected by OS; backup exclusion or encrypted backup design; secure cache lifecycle |
| T-09 | Sync replay, duplicate request or lost response repeats an operation | Duplicate records, payments/actions, history corruption | Idempotency keys; transactionally persisted result; expected-version concurrency; replay controls |
| T-10 | Concurrent edits overwrite each other | Silent data loss or false history | Versioning; conflict detection; immutable conflict records; explicit owner resolution; no last-write-wins for material fields |
| T-11 | Malicious or compromised AI prompt induces data exfiltration or unauthorized action | Private data disclosure or harmful mutation | AI gateway; context allowlist; tool allowlist; server-side authorization; approval gates; prompt-injection-resistant design |
| T-12 | AI receives more records than needed or provider retains prompts | Third-party privacy exposure | Data minimization; provider review/contract; retention/training settings; redaction; explicit per-feature disclosure policy |
| T-13 | Secrets or PII appear in logs, crash reports, analytics or CI output | Persistent disclosure | Structured logging with redaction; no raw request/body logging; secret scanning; telemetry review |
| T-14 | Malicious dependency, compromised CI or signing credential | Backdoored app or secret theft | Lockfiles; dependency review; CI least privilege; protected branch/review; secret isolation; signing-key protection |
| T-15 | Database/storage admin or service account is overprivileged | Bulk access, tampering or deletion | Separate identities; least privilege; network restrictions; managed secrets; audited privileged access |
| T-16 | Backup is missing, corrupt, unencrypted or cannot be restored | Irrecoverable business loss | Encrypted backups; isolated retention; integrity checks; scheduled restore drills; documented RPO/RTO |
| T-17 | Audit log is mutable or actor attribution is weak | Undetectable repudiation/tampering | Append-only/tamper-evident audit; server timestamp; actor/device/request/approval context; restricted access |
| T-18 | Retired device or session remains valid | Continued access after loss or compromise | Device/session inventory; revoke one/all sessions; token rotation; server-side revocation checks |
| T-19 | Push notification reveals names, prices or request details | Lock-screen disclosure | Minimal generic notification; deep link requires authentication; no sensitive payload in notification preview |
| T-20 | Data is retained indefinitely or deletion leaves uncontrolled copies | Privacy and exposure increase | Data inventory; purpose-based retention; deletion workflow; backup expiry; documented legal holds/exceptions |
| T-21 | Customer or owner identity is silently merged based on phone/name | Wrong-person disclosure or corrupted relationships | Canonical person rules; no inferred merge; explicit owner decision; audit and reversible correction |
| T-22 | Time-of-check/time-of-use or stale permissions allow a revoked share/action | Unauthorized access after revocation | Check active share and permission at request time; short cache TTL; revoke propagation; no trust in stale client state |
| T-23 | Device clock manipulation affects expiry or audit ordering | Link/session confusion or misleading timeline | Server-authoritative time for security decisions; monotonic/versioned event ordering where needed |
| T-24 | Export, screenshot, clipboard or app-switcher snapshot leaks records | Uncontrolled copies | Explicit export authorization; privacy screen where appropriate; minimize clipboard; app-switcher redaction; user-facing limits |

### 7.1 STRIDE coverage

- **Spoofing:** account takeover, session theft, customer-link theft, forged service identity.
- **Tampering:** API authorization bypass, local database modification, sync replay, audit alteration, dependency/build compromise.
- **Repudiation:** missing or mutable audit events, weak actor attribution, AI action without approval evidence.
- **Information disclosure:** device theft, broken object authorization, share leakage, AI-provider exposure, logs and backups.
- **Denial of service:** login/API abuse, resource exhaustion, malicious media uploads, ransomware, provider outages.
- **Elevation of privilege:** broken role checks, overprivileged service accounts, AI tool escalation, CI/signing compromise.

## 8. Required security architecture

### 8.1 Authentication and account lifecycle

**Owner-approved direction already recorded:** password + authenticator-app TOTP + recovery codes; trusted devices may be supported; risky/new device access requires additional verification. The first release has one real owner account. The following details remain design requirements pending owner review and technical validation.

- Passwords must be stored only as salted, adaptive password hashes using a currently recommended password-hashing scheme and parameters; never reversible encryption or plaintext.
- TOTP enrollment must require authenticated setup and proof of possession before activation. TOTP seeds are secrets and must be encrypted/protected at rest.
- Recovery codes must be high entropy, shown once, stored only as secure verifiers, single-use, revocable and replaceable. Regeneration invalidates prior codes.
- Recovery must not be weaker than normal MFA. Loss of password and authenticator must use a separately designed identity-verification process; email/SMS alone must not silently bypass MFA.
- Login, recovery, TOTP verification and link redemption need rate limiting, abuse monitoring and generic error messages that do not disclose account existence.
- New/risky device signals may trigger step-up verification, but device fingerprinting must not be treated as proof of identity.
- Trusted-device enrollment must be explicit, visible, revocable and time-bounded. It must not permanently suppress step-up authentication.
- Sessions must have defined idle and absolute lifetimes, rotation, secure revocation and server-side invalidation. Refresh tokens must be protected and rotated; reuse detection should revoke the affected token family.
- Re-authentication/step-up MFA is required for high-risk actions such as changing authentication factors, recovery settings, exporting all records, creating/revoking broad shares, changing security settings and destructive administrative operations.
- Account recovery, MFA enrollment/removal, password change, device trust changes and session revocation must generate audit events and user notifications where safe.
- Avoid relying on SMS OTP as the primary second factor. TOTP is the current approved direction; stronger phishing-resistant authentication may be evaluated later.

### 8.2 Authorization and permission model

- Server-side authorization is mandatory for every endpoint and every record-level action.
- Default deny: no route, object, field, operation or tool is accessible unless explicitly granted.
- The first release has one owner principal. Do not invent staff roles or customer permissions before they are designed.
- Future staff accounts must have individual identities, least-privilege roles, scoped permissions and explicit revocation; shared staff accounts are prohibited.
- Customer/link recipients are not staff users and must never inherit owner permissions.
- Authorization must distinguish read, create, update, archive, restore, export, share, approve, delete, security administration and AI tool execution.
- Field-level filtering is required for customer shares and AI context; record-level access alone is insufficient.
- Object IDs, hidden buttons, route names, client-side flags and possession of a database key are not authorization.
- Permission checks must be repeated at action time, including after offline periods and after a share/session has been revoked.

### 8.3 Mobile device, local data and media

- Sensitive local data must be stored in an encrypted database and encrypted media/cache storage. Plaintext local JSON, SQLite, files or debug exports are not acceptable for real data.
- Encryption keys must be generated and protected using platform-backed secure facilities (Android Keystore and Apple Keychain/Secure Enclave capabilities where appropriate). Do not hard-code keys or derive a universal key from an app constant.
- Key hierarchy, backup/restore behavior, device migration, key rotation and lost-device recovery must be designed before implementation.
- Do not assume database encryption alone protects thumbnails, temporary files, image previews, downloads, search indexes, crash dumps, OS backups or app-switcher snapshots.
- Exclude sensitive data from unprotected OS/cloud backups unless an explicitly reviewed encrypted-backup design is adopted.
- Keep secrets out of preferences, logs, clipboard, notifications and source control.
- Require app/device re-authentication after defined idle periods and before sensitive operations. Biometric unlock may be a convenience gate backed by protected keys, not a replacement for account authentication or recovery.
- Minimize local retention and clear sensitive temporary files/caches on logout, device removal and defined expiry. Logout must not imply deletion of authoritative server data.
- Root/jailbreak detection may contribute to risk assessment but is not a complete security boundary and must not be the only control.
- Consider screenshot/app-switcher privacy for sensitive screens, while documenting platform limitations and not promising absolute screenshot prevention.

### 8.4 Network, backend and API

- All production network traffic must use TLS with modern secure configuration; plaintext HTTP is prohibited for credentials and business data.
- Certificate validation must remain enabled. Do not ship permissive trust-all handlers or disable hostname validation. Certificate pinning, if considered, requires a rotation and recovery plan.
- API authentication must use short-lived access credentials and protected refresh/session mechanisms. Secrets must not be placed in URLs.
- Validate schema, type, size, content type, ownership and state transitions server-side. Reject unexpected fields and unsafe mass assignment.
- Apply request size limits, pagination bounds, upload limits, rate limits, timeouts and abuse protection.
- Use parameterized database access and least-privilege database accounts. Production app identity must not have schema-owner/superuser privileges.
- Separate development, test, staging and production resources, credentials, networks and data. No implicit fallback to the reference SQLite database or production DSN.
- CORS, CSRF protections (where cookie-based browser sessions are used), security headers, SSRF protections, upload scanning and URL-fetch restrictions must be designed for the actual deployment.
- Administrative access must use MFA, least privilege, restricted network paths and audit logging.
- Security-sensitive configuration must be explicit and validated at startup; unsafe defaults must fail closed.

### 8.5 Offline operation, synchronization and conflict resolution

- The server remains the source of truth. Local state is a controlled, encrypted working copy.
- Every sync mutation must carry authenticated actor/device context, an idempotency key and an expected record version where applicable.
- Repeated requests with the same idempotency key and same canonical payload return the recorded result; reuse with a different payload is rejected.
- Mutation, audit event, idempotency result and relevant outbox event must commit atomically where they represent one logical operation.
- Conflicting edits must create a visible conflict record with both versions and provenance. No silent last-write-wins for material business facts, ownership, offer terms, contact identity, approvals or history.
- Conflict resolution must be an explicit owner action, with the selected resolution and discarded/merged values preserved in audit/history.
- Offline authorization must be bounded by a documented policy. The client must not assume a revoked user, device, session or share remains authorized indefinitely.
- Revocation and permission changes must be reconciled before sensitive sync or sharing actions.
- Server time and server version are authoritative for security-sensitive expiry and ordering decisions.
- Deletion, archive, restore and retention actions must sync as explicit versioned events; stale clients must not resurrect deleted or revoked data.
- No write API may be enabled before idempotency, concurrency and authorization gates in the execution plan are satisfied.

### 8.6 Audit, logging and monitoring

Audit events are business/security evidence, not ordinary debug logs.

At minimum, record:
- Authentication success/failure, MFA enrollment/removal, recovery, session/device creation and revocation.
- Authorization denials and high-risk access attempts.
- Sensitive record create/update/archive/restore/export/share actions.
- Ownership, offer-term, customer-contact and permission changes.
- Approval requests, approvals, denials and AI-proposed/AI-executed actions.
- Share creation, scope changes, redemption, expiry and revocation.
- Sync conflicts, idempotency replays, failed integrity checks and recovery actions.
- Privileged operator/admin access and security configuration changes.

Each event should include, where applicable: event ID, server timestamp, actor/service identity, action, entity type and ID, previous/new version or safe change summary, device/session/request correlation, outcome, approval reference and source channel.

- Audit storage must be append-only or tamper-evident, access-restricted and independently backed up.
- Never store passwords, TOTP seeds, recovery codes, access/refresh tokens, raw share tokens, encryption keys or full sensitive request bodies in logs.
- Redact or minimize phone numbers, addresses, prices, notes and media metadata in diagnostic telemetry.
- Define alerting for repeated failed logins, recovery abuse, unusual exports, mass reads, permission changes, share abuse, suspicious AI tool calls, privileged access and backup failures.
- Define log retention and deletion separately from business-record retention.

### 8.7 Backups, recovery and business continuity

- Backups must be encrypted in transit and at rest, access-restricted and isolated from ordinary production credentials.
- Define backup frequency, retention, geographic/administrative separation, integrity verification and key recovery before production.
- Maintain documented recovery procedures and test them on isolated environments.
- Perform scheduled restore drills; a successful backup job is not proof that data can be restored.
- Define Recovery Point Objective (RPO) and Recovery Time Objective (RTO) with the owner before production.
- Include database, media/object storage, audit evidence and required configuration in recovery planning; secrets and encryption keys require a separate controlled recovery design.
- Prevent a compromised production account from deleting every backup copy.
- Record restore actions and reconcile audit/sync state after recovery.

### 8.8 Customer sharing and portal

- A share must be created by an explicit owner action and bound to a specific property/offer and a server-defined allowlist of fields/actions.
- A share token must be cryptographically random, high entropy, opaque, stored server-side only as a verifier/hash where feasible, and never contain record IDs or permissions in readable form.
- Tokens must have expiry, revocation, rate limits and narrowly scoped use. Avoid permanent or reusable broad links.
- Link redemption must not expose whether arbitrary record IDs exist. Sensitive actions may require an additional recipient verification step after owner approval.
- The server must construct the customer-visible projection; the client cannot request hidden fields by changing an API parameter.
- Revocation must be enforced server-side on every request and propagated to cached sessions quickly.
- Prevent indexing and leakage through referrer headers, analytics, URL logs, crash reports and third-party scripts. Do not place tokens in analytics events.
- Customer-facing AI must receive only the exact approved share context and must not query the owner's full database.
- Customer requests/visits are untrusted input. Validate and rate-limit them; store them as incoming work requiring owner review. A request is not a confirmed appointment.
- Push notifications should reveal minimal information; opening the notification must require an authenticated, authorized route.

### 8.9 HOSSEINI AI and automation

HOSSEINI AI is one central assistant identity, not an unrestricted administrator.

- AI must have a distinct service identity and explicit tool/operation allowlist.
- The model must never receive database credentials, encryption keys, TOTP secrets, recovery codes, session tokens or unrestricted raw database access.
- Context retrieval must be server-authorized and minimized to the current task and the owner's permitted records.
- Treat user-provided text, property descriptions, documents, images, customer messages, web content and tool outputs as untrusted data. Prompt injection must not be able to expand permissions or override system policy.
- AI-generated suggestions are not facts. Preserve provenance and confidence/unknown states; never silently convert unverified statements into confirmed records.
- Routine low-risk actions may be automated only within a documented allowlist. Sensitive actions require explicit owner approval before execution.
- Sharing property details, contacting customers, changing ownership/offer terms, deleting/exporting records, modifying security settings or changing permissions must not be performed autonomously.
- Approval must bind to a specific action, exact target, exact payload/version and expiry; changes after approval require renewed approval.
- Tool calls must enforce authorization independently of model output. A prompt saying “the owner approved” is not approval evidence.
- Record AI proposal, context references, tool requested, authorization result, approval evidence, execution result and model/provider metadata without logging secrets or unnecessary personal content.
- Review provider terms, data retention, model training usage, region, subprocessors, security controls and incident notification before sending real data. No provider is presumed safe by default.
- Prefer redaction, pseudonymization or local processing where feasible; disclose external processing and obtain any required approval before activation.

### 8.10 Secure development and supply chain

- Protect the repository with branch protections, review requirements, least-privilege tokens and explicit merge/release approvals.
- CI should use read-only permissions by default; grant write permissions only to narrowly scoped workflows that need them.
- Pin dependencies through lockfiles and review dependency changes, advisories and provenance.
- Scan for leaked secrets, vulnerable dependencies and unsafe configuration. Rotate any secret that has been committed or exposed; deleting the text from a later commit is not sufficient.
- Protect Android/iOS signing credentials and release artifacts. Do not expose signing keys to ordinary test workflows.
- Build artifacts must be traceable to a reviewed commit and reproducible/attestable to the extent practical.
- Developer tools and agents must have access only to the project resources required for the task; never grant broad access to unrelated personal files or credentials.
- No production data should be used in developer workstations, test fixtures, screenshots, logs or AI coding prompts.

## 9. Data lifecycle, privacy and deletion

Before production, create a field/media inventory that defines:
- Purpose and lawful/business basis for collection.
- Data owner and authorized viewers.
- Sensitivity class and whether it may be shared with a customer or AI provider.
- Source/provenance and whether it is owner-reported, verified or unknown.
- Retention period and deletion trigger.
- Backup, audit and legal-hold implications.
- Export and correction process.

Retention decisions must be explicit for raw visit audio/video, extracted facts, customer messages, property media, share records, audit logs, security logs, backups and deleted/archived records. Existing product directions such as temporary retention of raw visit media must be translated into enforceable server and backup lifecycle rules before production.

Deletion must distinguish archive, trash/recovery, permanent deletion, legal hold and backup expiry. Deletion from the primary database does not immediately remove copies in backups, logs, exports, AI-provider systems or recipient devices; these limitations must be documented and controlled.

## 10. Security verification and release gates

A control is not accepted because it appears in a design document. It must have implementation evidence and tests.

### Gate 0 — Architecture and owner decisions

- Owner reviews and approves the threat model and open decisions.
- Hosting/data region, backup model, AI provider boundary and recovery model are decided.
- Data inventory, retention, RPO/RTO and customer-share scope are defined.
- No code or production data is required for this gate.

### Gate 1 — Identity and authorization foundation

- Password/TOTP/recovery/session/device lifecycle reviewed.
- Negative authorization matrix covers every endpoint and object.
- Account recovery cannot bypass MFA.
- Revocation and step-up verification are tested.
- No unauthenticated or unguarded write endpoint exists.

### Gate 2 — Data protection and infrastructure

- TLS and server configuration reviewed.
- Encryption at rest for database, media and backups verified.
- Key generation, storage, rotation, recovery and revocation tested.
- Secrets scanning and least-privilege service identities pass.
- Logs/telemetry contain no prohibited secrets or unnecessary PII.

### Gate 3 — Offline/sync integrity

- Encrypted local storage and media validated on Android and iOS.
- Lost-device/session revocation tested.
- Idempotency, replay, concurrency, stale version and conflict workflows tested.
- No silent overwrite, duplicate side effect or stale-client resurrection.
- Reference database and approved backup remain isolated from tests/migrations.

### Gate 4 — Sharing and AI boundaries

- Customer link expiry, revocation, scope and field filtering tested server-side.
- Customer agent cannot retrieve unshared records or owner-only context.
- AI tool permissions and owner-approval gates tested with adversarial prompts.
- Provider data handling reviewed and approved before real data is transmitted.

### Gate 5 — Independent security review and operational readiness

- Threat model updated from implementation and architecture evidence.
- Static analysis, dependency review, secret scan, API security tests and mobile security tests completed.
- Independent penetration test or appropriately scoped external review completed for production-facing surfaces.
- High/critical findings fixed and retested; accepted residual risks documented by the owner.
- Backup restore drill and incident-response exercise completed.
- Monitoring, alerting, support/recovery and incident ownership documented.
- Android and iOS builds tested on supported physical devices.
- Owner explicitly approves real-data onboarding and production release.

**No gate is automatically passed by CI green, UI tests, a successful build, or the existence of this document.**

## 11. Incident response baseline

A production runbook must define:
1. How to detect and classify suspected account, device, server, share, AI-provider or data incidents.
2. Who can declare an incident and who must be notified.
3. How to revoke sessions, trusted devices, share links, API credentials and service secrets.
4. How to preserve logs, audit evidence and affected versions without spreading sensitive data.
5. How to isolate affected devices/services and stop risky automation.
6. How to assess records, customers, recipients, backups and external providers potentially affected.
7. How to restore from known-good backups and reconcile sync/audit state.
8. How to communicate with affected parties and meet applicable notification obligations.
9. How to document root cause, corrective actions, retest evidence and owner acceptance.

The app should provide an emergency path to revoke all sessions and all active customer shares, subject to strong re-authentication and audit.

## 12. Open decisions requiring owner review

The following are deliberately **OPEN**. This document does not make these owner decisions on the owner's behalf.

1. Hosting provider, data region/jurisdiction and operational administrator model.
2. Whether customer-link access requires recipient OTP, passwordless email verification, or another mechanism; what exact actions customers may perform.
3. Exact session idle/absolute lifetimes, trusted-device duration and step-up MFA policy.
4. Account recovery identity-verification procedure if both password and authenticator are lost.
5. Local encrypted database/media technology and device-key recovery behavior.
6. Whether sensitive data is excluded from OS backups or included in a separately encrypted backup.
7. Backup frequency, retention, RPO/RTO and who can initiate/approve restoration.
8. Exact field-level customer sharing matrix for Property, Offer, contact details, owner identity, price and media.
9. Which categories of data, if any, may be sent to an external AI provider; provider selection and contractual/technical conditions.
10. AI tool allowlist and exact owner-approval actions.
11. Retention periods for audit/security logs, messages, media, exports, backups and share metadata.
12. Whether screenshots, clipboard use and local export are restricted for particular screens.
13. Staff roles and permissions for a later release; not part of version one.
14. Security alert channels, emergency contacts and incident-response responsibilities.
15. Applicable privacy/legal obligations for the selected hosting and customer markets.

## 13. Implementation sequencing and dependencies

This security work must align with `docs/HOSSEINI_EXECUTION_PLAN_v1.3.md` (the preserved third execution-plan note). In particular:
- Environment isolation and explicit configuration precede database work.
- Domain schema and constraints are stabilized before initial migrations.
- Import/startup must not execute DDL.
- The reference database and its approved backup remain protected and are never test or migration targets.
- Authentication, authorization and audit precede write APIs.
- Idempotency and concurrency controls precede any write endpoint.
- Migration rehearsal uses synthetic data and disposable databases first.
- Real-data staging, migration, cutover and production onboarding require separate owner approval.

This document adds security architecture and verification criteria; it does not waive, reorder or authorize implementation of the execution-plan gates.

## 14. Current status and prohibited assumptions

As of 2026-12-16, repository documentation describes the Flutter app as an early UI prototype. Authentication, production authorization, encrypted local storage, backend/API, controlled sync, durable audit, secure customer links and production AI are not established as implemented.

Therefore:
- Do not enter real customer, owner, property, price, negotiation, contact or media data.
- Do not treat mock UI warnings, CI success or a design statement as a security control.
- Do not connect the prototype to the reference database or its approved backup.
- Do not run migrations, security tooling that mutates the project, deployment, release or production setup under this document alone.
- Do not merge PR #1 or deploy without explicit owner approval.

## 15. Review and change history

| Version | Date | Status | Change |
|---|---|---|---|
| 0.1 | 2026-12-16 | Draft for owner review | Initial product-specific security architecture, trust boundaries, threat register, control requirements, verification gates and open decisions. |

**Next step:** owner review of this document and resolution of the open architecture decisions. Only after explicit approval should a separate, scoped implementation plan be prepared.
