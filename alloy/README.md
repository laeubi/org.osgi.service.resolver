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

## Modelling principles

* Scopes are small.
  A resolution problem usually involves only a handful of resources, so exact numbers do not matter, only whether values are distinguishable.
  For example, a version like `1234.567.89` is modelled as `1.0.0` unless a distinction is required.
* Only aspects relevant for resolution are modelled.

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
