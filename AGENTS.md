# Repository Design Rules

This repository is a personal infrastructure repository.

It is not a generic template and does not need to optimize for direct reuse by other people.
Personal assumptions are acceptable when they are deliberate, stable, and reduce maintenance cost.

At the same time, this repository manages more than one kind of system:

- a primary desktop/workstation
- home network and edge infrastructure
- public VPS nodes
- self-hosted applications and platform services
- custom Nix packages and NixOS modules

Because of that, changes should optimize for long-term clarity, explicit composition, and low operational friction.

## Core Principles

### 1. Keep the repository feature-first, not host-first

Prefer adding behavior to a feature module when the behavior is conceptually a feature.

Use host profiles to:

- select which features a node uses
- provide node-specific values
- declare hardware, disks, addresses, secrets, domains, and machine identity

Do not let a host profile become a second monolithic `configuration.nix`.

If a profile starts carrying multiple unrelated concerns, split it by responsibility or move reusable behavior back into feature modules.

### 2. Optimize for this repository, not for abstract purity

This repository is allowed to depend on personal conventions, a fixed user model, persistence strategy, secret management, and a specific operational style.

Do not generalize just for the sake of generalization.

Abstract only when it improves at least one of these:

- readability
- consistency
- safety
- reuse within this repository
- ease of future changes

### 3. Prefer explicit composition over hidden composition

A future reader should be able to tell why a node gets a capability by following a short and predictable chain.

Prefer explicit imports and explicit option wiring.

Avoid making runtime values silently double as composition selectors unless that relationship is intentional and documented in code.

If a node identity is used for composition, keep the distinction clear between:

- deployment node key
- runtime hostname
- public domain identity

These may be equal, but should not be treated as automatically interchangeable without reason.

### 4. Paths should remain meaningful

Directory structure is documentation.

Names should describe the concern being configured, not just where the file happened to be placed.

Avoid vague buckets such as `misc`, `temp`, or ever-growing `osSpecific` files unless the file truly represents one coherent concern.

If a file becomes a dumping ground, split it.

## Layer Responsibilities

### `modules/flake`

Use this layer only for flake-level wiring:

- flake-parts setup
- input declaration helpers
- top-level outputs
- configuration constructors

Avoid placing node behavior or service behavior here.

### `modules/lib`

Use this layer for constructors and helper functions that shape repository composition.

Keep helpers small, obvious, and tied to repository structure.

Avoid turning `lib` into a second configuration layer.

### `modules/substrate`

Use this layer for foundational shared behavior that many nodes rely on.

Examples of the kind of responsibility that belongs here:

- base system defaults
- persistence substrate
- identity substrate
- shared home-manager integration
- system-wide assumptions used across multiple roles

This layer should provide infrastructure foundations, not node-specific policy.

### `modules/presets`

Use presets for role bundles.

A preset should answer:

- what kind of machine or usage role is this?

Examples:

- desktop
- server
- other role bundles

Presets may combine many features, but should avoid embedding machine-specific values.

### `modules/profiles/<name>`

Profiles represent concrete nodes.

A profile should answer:

- which roles and features does this node use?
- what values are unique to this node?

Node-specific values belong here, including:

- networking identity
- host keys and host-specific secret references
- storage and hardware configuration
- domain bindings
- per-node service instance values

If node-specific logic becomes widely repeated across nodes, promote the repeated behavior into a feature or service module and leave only the per-node values in the profile.

### `modules/services`

Use this layer for first-class service modules that expose structured options and encapsulate service lifecycle logic.

A service module should prefer:

- clear options
- safe defaults
- assertions for invalid combinations
- well-defined systemd behavior
- explicit integration points for persistence, reverse proxying, and secrets

Host profiles should instantiate services, not reimplement service internals.

### Service Option Namespace

This repository distinguishes between:

- native or upstream `services.*` options
- repository-local wrapper or orchestration options

Repository-local wrapper interfaces must not occupy the top-level `services.*` namespace.

If this repository adds a local abstraction around an upstream service, container, package, or multi-service bundle, expose that abstraction under:

- `local.<name>` for non-service concerns
- `local.services.<name>` for repository-local service wrappers

Use top-level `services.*` only for:

- upstream NixOS module options
- module options that are intentionally meant to behave as native service interfaces rather than repository-local wrappers

This rule exists so deployment-time reading stays unambiguous:

- `services.*` means the actual runtime service surface
- `local.services.*` means repository-local composition, policy, and instance wiring

When a local wrapper configures an upstream module, the wrapper may write into `services.*` internally, but its public interface must remain under `local.services.*`.

### `modules/applications`

Use this layer for user-facing or machine-facing application features.

If an application spans both NixOS and Home Manager, keeping both sides near each other is preferred.

### `modules/pkgs`

Use this layer for custom packages only.

Package build logic should stay separate from host configuration logic.

If a package exists mainly to support a service module in this repository, keep the boundary clear:

- package in `modules/pkgs`
- service behavior in `modules/services`

## Feature Design Rules

### A feature may span multiple configuration classes

It is good and expected for one feature to define both:

- `flake.modules.nixos.<aspect>`
- `flake.modules.homeManager.<aspect>`

when they represent the same concern.

Keep cross-class behavior close together when that improves understanding.

### Incremental extension is allowed

Multiple files may extend the same aspect when they are truly part of one concern.

This is useful for:

- splitting a large feature
- separating optional parts of the same feature
- keeping related logic readable

Do not split a feature across many files without a clear boundary.

If understanding one aspect requires hunting through too many unrelated files, the split has gone too far.

When splitting one aspect across multiple files, prefer multiple normal `.nix` files that each continue to define the same `flake.modules.<class>.<aspect>`.

When one aspect is split into multiple files, prefer a directory prefix with short filenames over long flat filenames.

Prefer:

- `headscale/options.nix`
- `headscale/runtime.nix`

Avoid:

- `headscale-options.nix`
- `headscale-runtime.nix`

Do not hide real module fragments behind private helper file extensions just to keep them out of the tree.

Use non-module helper files only when the file is truly not a module fragment, for example pure data or helper logic that should not itself extend a `flake.modules` aspect.

### Prefer structured options over profile-side ad hoc glue

When the same kind of instance wiring appears more than once, add options to the module instead of repeating profile glue.

Typical candidates:

- nginx exposure
- ACME integration
- persistence paths
- database connection wiring
- service account creation
- firewall opening

Keep host profiles focused on values and enablement.

### Use assertions for non-obvious constraints

When a feature has combinations that can silently misconfigure a system, express the constraint with assertions in the module.

Do not rely on tribal knowledge when the module can state the rule itself.

## Composition Rules

### Prefer role composition before node specialization

The expected order of thinking is:

1. base substrate
2. role preset
3. feature selection
4. node-specific overrides

Try not to invert this unless there is a strong reason.

### Keep identity explicit

Node identity is important in this repository.

When composing systems, be clear about which identifier is being used:

- profile name
- machine hostname
- service domain
- cluster or control-plane identity

If one identifier is being used as a stand-in for another, that should be an intentional repository rule, not an accidental shortcut.

### Avoid cross-layer surprises

A change in one layer should not silently reshape another layer unless that relationship is the purpose of the abstraction.

Examples of surprises to avoid:

- runtime networking values controlling unrelated composition
- a base module unexpectedly choosing a node-specific feature
- a preset hardcoding values that belong to a profile

## Operational Rules

### Treat this repository as an operations surface, not only a codebase

Changes should consider:

- deployability
- rollback behavior
- persistence behavior
- secret flow
- reverse proxy exposure
- service startup ordering

If a feature adds meaningful operational complexity, prefer giving it a clear module interface instead of hiding details in a profile.

### Strengthen tooling when complexity grows

When the repository grows, prefer adding or improving:

- checks
- apps
- helper commands
- development shells

Operational workflows should become more explicit over time, not less.

## Change Heuristics

When modifying or adding something, use these heuristics:

### Put it in a feature module when

- it describes one reusable concern inside this repository
- it may be used by more than one node or role
- it benefits from structured options
- it has both NixOS and Home Manager sides

### Put it in a preset when

- it is a role bundle
- it mainly selects and combines features
- it should stay free of node-specific values

### Put it in a profile when

- it is truly specific to one node
- it binds concrete infrastructure values
- it instantiates a feature for that node

### Split a file when

- it contains multiple unrelated concerns
- it mixes reusable logic and node-local policy in a confusing way
- its name no longer matches its real responsibility

### Do not abstract yet when

- the pattern appears only once
- the abstraction would hide more than it clarifies
- the abstraction would create a second way to do the same thing

## Preferred Style For Future Changes

- Favor consistency over novelty.
- Favor explicitness over cleverness.
- Favor repository-local reuse over hypothetical outside reuse.
- Favor stable names over fashionable names.
- Favor clear module boundaries over giant profile files.
- Favor structured module options over repeated host-side glue.

When in doubt, choose the design that makes future modifications easier for a single maintainer operating a personal but multi-role infrastructure repository.

## Quick Change Checklist

Before finalizing a change, quickly check the following:

- Is this change in the right layer: `feature`, `preset`, `profile`, `service`, `package`, or `substrate`?
- If the behavior is reusable inside this repository, should it live in a module instead of a profile?
- If the behavior is node-specific, did I keep it in the profile instead of pushing it into a shared layer?
- Does the file name and path still accurately describe the concern after this change?
- Did I keep composition explicit, instead of introducing a new hidden dependency or selector?
- If identity is involved, am I being clear about profile name, hostname, and public service identity?
- If I repeated host-side glue, should this become a structured module option instead?
- If I added or changed a repository-local service wrapper, is its public interface under `local.services.*` rather than top-level `services.*`?
- If this is a service change, did I consider persistence, secrets, startup ordering, firewall exposure, and reverse proxying?
- If I split or extended an aspect, is the boundary between files still easy to understand?
- If one aspect now spans multiple files, did I use a directory prefix plus short filenames instead of long flat filenames?
- Will this change make future modifications easier, or did it only move complexity around?
