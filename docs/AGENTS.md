# AGENTS.md --- Sasacation Flutter App

## Project context

This repository contains the Sasacation Traveler App built with Flutter.
It is part of a B2B2C travel platform: - Travel operators are the
primary business customers. - Travelers use this mobile app to discover
packages, book, pay, and manage trip information. - The Operator
Workspace is a separate web application. - The Node.js/Express backend
is the source of truth for business rules, identity, authorization,
booking, and payment.

Read `SASACATION_MASTER_SPEC.md` before making product- or
architecture-level changes. If the master spec is not present in this
repository, use the canonical copy supplied by the project owner. Do not
invent missing product decisions.

## Mandatory engineering principle

**Evolve the existing codebase; do not rewrite from scratch.**

1.  Inspect the current branch, architecture, dependencies, conventions,
    and relevant feature before editing.
2.  Reuse existing screens, BLoC/Cubit, repositories, API clients,
    routing, models, and design components when viable.
3.  Prefer small, additive, reversible changes.
4.  Preserve working features and existing API contracts.
5.  Refactor only the smallest boundary needed for the task.
6.  Do not replace a library, state-management approach, routing system,
    or app architecture without evidence and explicit approval.
7.  Never remove existing functionality merely because a new
    implementation seems cleaner.

## Existing architecture guidance

The reviewed application uses Flutter with BLoC/Cubit-style state
management, repositories, Dio, and GoRouter. Treat this as an audit
observation, not a guarantee that every current branch is identical.
Reinspect the actual checkout before implementation.

-   Follow established feature and folder conventions.
-   Reuse the configured Dio client and existing repository layer.
-   Do not introduce direct HTTP calls from widgets when a
    repository/API-client pattern exists.
-   Keep UI, state management, data access, and domain rules
    appropriately separated.
-   Follow existing error/result conventions, improving them
    incrementally where necessary.
-   Do not create parallel implementations of authentication, payment,
    notifications, or booking without first auditing existing modules.

## Backend contract and security

-   The backend is authoritative for price, availability, booking
    status, payment status, and permissions.
-   Never calculate a final payable amount as an authority on the
    client.
-   Never treat a payment redirect/deep link as proof of successful
    payment.
-   Do not store long-lived secrets or privileged credentials in the
    app.
-   Do not trust organization IDs or role claims supplied only by
    client-side state.
-   Handle expired sessions and unauthorized responses consistently with
    the existing auth flow.
-   Keep existing hotel booking behavior separate from package/departure
    booking unless the backend contract explicitly defines a compatible
    shared interface.

## Configuration

-   Do not hardcode development, LAN, emulator, or production API URLs
    in feature code.
-   Use the repository's existing environment/flavor configuration if
    available; if absent, propose a minimal additive solution.
-   Never commit `.env` secrets, signing keys, Firebase private keys, or
    production credentials.
-   Do not log access tokens, payment credentials, or unnecessary
    personal data.

## Testing and validation

Before changing code, identify the relevant test and validation commands
from `pubspec.yaml`, CI, and repository documentation. Run the narrowest
relevant tests first, then broader checks when practical.

For Flutter changes, consider: - `flutter analyze` - relevant
`flutter test` suites - build validation for the affected target when
feasible

Do not claim a command passed unless it was actually run. Report
commands that could not be run and why.

## Change workflow

1.  Inspect repository status and current branch. Do not overwrite
    uncommitted user changes.
2.  Read relevant feature code and its callers/tests.
3.  Summarize the current implementation and proposed minimal change.
4.  Identify API compatibility, navigation, persistence, and platform
    risks.
5.  Wait for approval before broad refactors, destructive changes,
    schema assumptions, or dependency migrations.
6.  Implement in small steps.
7.  Add/update tests and documentation.
8.  Report changed files, behavior, tests run, known limitations, and
    follow-up work.

## Explicit non-goals unless requested

-   Do not implement Operator Workspace UI in this Flutter repository.
-   Do not migrate the backend to NestJS, TypeScript, Prisma, or
    microservices as part of an ordinary feature task.
-   Do not rewrite the app architecture.
-   Do not remove existing traveler features such as hotel flows,
    itineraries, groups, notifications, or AI without an approved
    product decision.
