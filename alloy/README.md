# Alloy model of the OSGi Resolver specification

This module contains a formal model of the OSGi Resolver specification written in [Alloy](https://alloytools.org).
The model is built incrementally.
Every step is small, so that it is easy to review and to reason about.

The resolver specification builds on the Core Framework specification (module layer).
Where the model relies on the specification text, the Alloy source links to the relevant section of https://osgi.github.io/osgi/core/.
Where the specification is vague, incomplete or ambiguous, this is called out explicitly in the source and in the section of the module below.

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

A `Version` has the three numeric parts `major`, `minor` and `micro`.

* The qualifier is omitted.
  It only has marginal influence on resolution (it is merely the last tie-breaker in the ordering).
* Parts are non-negative integers.
  The default version `0.0.0` is available as `zero`.
  The grammar allows arbitrarily large numbers, the model relies on small `Int` scopes instead.
* Versions are unique by value, so two atoms never represent the same version.
* `lt` and `lte` define the natural order: `major`, then `minor`, then `micro`.

The `orderIsStrictTotal` check validates the order and `example` shows an instance.

Assessment: the grammar and ordering are fully specified for this purpose, nothing is vague so far.

### `values.als`

Spec: [typed attributes](https://osgi.github.io/osgi/core/framework.module.html#i3306043) and the [comparison rules of filters](https://osgi.github.io/osgi/core/framework.module.html#framework.module.filtersyntax).

A `Value` is what an attribute can hold.
The type of a value decides how it compares, for example versions are not compared as strings.
Currently there are two types:

* `StringValue`: wraps the native Alloy `String`, so equality works out of the box.
  Alloy has no string operations, so substring matching would need a dedicated model.
* `VersionValue`: wraps a `Version` and is ordered like it.

`equal`, `less` and `lessOrEqual` compare values.
Values of different types never compare, which matches the spec: if no comparison rule applies, the result is `false`.

Not modelled yet:

* `Long`, `Double` and multi-valued attributes (`List`).
  They are needed by some namespaces (e.g. a list of versions) and will be added when a namespace requires them.
* Ordering and substring matching of strings.
  Lexicographic ordering is irrelevant for the namespaces considered so far.

Assessment: the spec states that the type of the attribute value defines the comparison and that a failing conversion or comparison yields `false`.
It does not say what happens if capabilities of the same namespace use different types for the same attribute, this is left to the filter semantics.
