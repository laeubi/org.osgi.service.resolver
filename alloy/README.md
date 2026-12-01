# Alloy model of the OSGi Resolver specification

This module contains a formal model of the OSGi Resolver specification written in [Alloy](https://alloytools.org).
The model is built incrementally.
Every step is small, so that it is easy to review and to reason about.

The resolver specification builds on the Core Framework specification (module layer).
Where the model relies on the specification text, the Alloy source links to the relevant section of https://osgi.github.io/osgi/core/.
Where the specification is vague, incomplete or ambiguous, this is listed under *Specification notes* in the section of the module below.

## Build

The module is only part of the reactor when the `alloy` profile is active:

    mvn -Palloy verify

## Tests

Each model has a JUnit test class (e.g. `VersionsTest` for `versions.als`) that states what is expected from the model.
Tests either run a named `check` or `run` command of the model, or append a small snippet with an additional command, so the expectation is visible in the test name.
Every named command of a model must be used by its test class, otherwise the test fails.
The tests use the pure Java SAT4J solver and need Java 17 (required by Alloy).

## Modelling principles

* Scopes are small.
  A resolution problem usually involves only a handful of resources, so exact numbers do not matter, only whether values are distinguishable.
  For example, a version like `1234.567.89` is modelled as `1.0.0` unless a distinction is required.
* Only aspects relevant for resolution are modelled.
* The model follows the vocabulary of the Resolver specification: resources, capabilities and requirements.
  Bundles and manifest headers (e.g. `Provide-Capability` syntax) belong to the framework layer and are not modelled.
  The resolver only sees typed values.

## Modules

### `versions.als`

Spec: [Version](https://osgi.github.io/osgi/core/framework.module.html#i2655136), ordering in [`org.osgi.framework.Version`](https://osgi.github.io/osgi/core/framework.api.html#org.osgi.framework.Version).

* `Version` has the numeric parts `major`, `minor` and `micro`, all non-negative.
* The qualifier is omitted, it only breaks ties in the ordering.
* `lt` and `lte` order by `major`, then `minor`, then `micro`.
* `zero` is the default version `0.0.0`.
* Two versions with equal parts are the same atom.

Specification notes: none.

### `values.als`

Spec: [typed attributes](https://osgi.github.io/osgi/core/framework.module.html#i3306043) and the [comparison rules of filters](https://osgi.github.io/osgi/core/framework.module.html#framework.module.filtersyntax).

* `Value` is what an attribute can hold, its type decides how it compares.
* `StringValue` wraps the native Alloy `String`.
* `VersionValue` wraps a `Version` and is ordered like it.
* `equal`, `less` and `lessOrEqual` compare values.
  Values of different types never compare.

Not modelled: `Long`, `Double`, multi-valued attributes (`List`), ordering and substring matching of strings.

Specification notes:

* If capabilities of one namespace use different types for the same attribute, the spec only implies that comparison fails (result `false`).

### `namespaces.als`

Spec: [Resource API Specification](https://osgi.github.io/osgi/core/framework.resource.html) (6.3 Namespaces), API `Capability.getNamespace` and `Requirement.getNamespace`.

The namespace is the type of a capability and a requirement, they can only match when they are in the same namespace.

* `Namespace` has a `name`, e.g. `osgi.identity`, `osgi.wiring.package` or `osgi.ee`.
  The API exposes a namespace only as this string.
* Namespaces are unique by name.

### `resources.als`

Spec: [Resource API Specification](https://osgi.github.io/osgi/core/framework.resource.html) (6.1 Introduction, 6.2 Resources, 6.3 Namespaces), API `org.osgi.resource`.

* `Resource` declares its `capabilities` and `requirements`.
  Every capability and requirement is declared by exactly one resource (`declaringResource`).
* `Capability` and `Requirement` each have a `namespace` (see `namespaces.als`), `attributes` (name to `Value`) and `directives` (name to string).
* A resource never declares the same capability or requirement twice (same namespace, attributes and directives).
  Since the API includes the resource in the equality, capabilities and requirements of different resources are never equal.
* `capabilitiesIn` and `requirementsIn` look up what a resource declares in a namespace.

Not modelled: the meaning of directives, case insensitivity of attribute names, hosted capabilities and requirements.

Specification notes:

* The equality of capabilities and requirements is only stated in the API documentation ([`Capability.equals`](https://osgi.github.io/osgi/core/framework.api.html#org.osgi.resource.Capability.equals-Object-), [`Requirement.equals`](https://osgi.github.io/osgi/core/framework.api.html#org.osgi.resource.Requirement.equals-Object-)), not in the specification chapter.
* Because the declaring resource is part of the equality, a resolver can treat resources, capabilities and requirements as identity objects.
  This holds only if a resource never declares duplicates (same namespace, attributes and directives), which the specification does not state.
  The model assumes it.
* `Requirement.getResource()` may return `null` for synthesized requirements, which the Resolver specification does not mention.
  The resolver only handles requirements of resources, so the model requires a resource.
* Requirement attributes have no specified semantics.

### `filters.als`

Spec: [Filter Syntax](https://osgi.github.io/osgi/core/framework.module.html#framework.module.filtersyntax).

* `Filter` has a `matches` relation to the capabilities it matches, defined by the semantic facts.
  Filters are finite trees.
* `And`, `Or` (at least one operand) and `Not` combine filters.
* `Present`, `Equal`, `GreaterEq` and `LessEq` compare the attribute of a capability, `attribute` is the name and `value` a typed `Value`.
* A comparison with a missing attribute is false, so a `Not` of it matches.
* A version range such as `[a,b)` needs no model of its own: it is the filter `(&(version>=a)(!(version>=b)))`.

Not modelled: substring and approximate (`~=`) matching, strings as ordered values, case insensitivity of attribute names, multi-valued attributes, and the requirement `filter` directive (the filter is not yet linked to a requirement).

Specification notes:

* The filter value is a string that the framework converts to the type of the compared attribute.
  The model expects the filter to have the right type from the start, so a filter value of another type than the attribute never matches.
  The specification behaves differently only for capabilities whose attribute has an unexpected type.
* Approximate matching is implementation specific.
