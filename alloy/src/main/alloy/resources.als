/**
 * Resources, capabilities and requirements.
 *
 * Resolution is added in later steps.
 *
 * Spec: https://osgi.github.io/osgi/core/framework.resource.html (6.1 Introduction, 6.2 Resources, 6.3 Namespaces)
 * Spec: https://osgi.github.io/osgi/core/framework.resource.html (6.3.1 Matching)
 */
module resources

open values
open namespaces
open filters

/**
 * A resource declares capabilities and requirements.
 * Resources are distinct by identity (equal content and location in the API).
 */
sig Resource {
	capabilities : set Capability,
	requirements : set Requirement
}

/**
 * A capability lives in a namespace.
 * Attribute and directive names are unique per capability.
 * Names are case insensitive in filters, which is ignored for now.
 * The meaning of directives is added in later steps, here they are plain strings.
 */
sig Capability {
	namespace : one Namespace,
	attributes : one Dictionary,
	directives : String -> lone String
}

/**
 * A requirement names the namespace of the capabilities it needs (a string, as
 * in Requirement.getNamespace) and optionally a filter on their attributes.
 * Without filter any capability of the namespace can satisfy it.
 * Other attributes and directives are not needed by the resolver, see README.md.
 */
sig Requirement {
	namespace : one String,
	filter : lone Filter
}

/**
 * Every capability and requirement is declared by exactly one resource.
 * The API permits requirements without a resource (e.g. ad-hoc requirements
 * used to query a repository), but the resolver only works with requirements
 * of resources, see README.md.
 */
fact declaredByOneResource {
	all c : Capability | one capabilities.c
	all q : Requirement | one requirements.q
}

/** The resource declaring the capability or requirement. */
fun declaringResource[x : Capability + Requirement] : one Resource {
	capabilities.x + requirements.x
}

/** The capabilities the resource declares in the namespace. */
fun capabilitiesIn[r : Resource, ns : Namespace] : set Capability {
	r.capabilities & namespace.ns
}

/** The requirements the resource declares in the namespace with the given name. */
fun requirementsIn[r : Resource, name : String] : set Requirement {
	r.requirements & namespace.name
}

/**
 * A resource never declares the same capability twice.
 * The API defines capabilities as equal if namespace, directives, attributes
 * and resource are equal. As the resource is part of the equality, capabilities
 * of different resources are never equal, so only duplicates within a resource
 * are excluded here.
 * Spec: https://osgi.github.io/osgi/core/framework.api.html#org.osgi.resource.Capability.equals-Object-
 */
fact uniqueCapabilities {
	all disj a, b : Capability |
		capabilities.a != capabilities.b or a.namespace != b.namespace
		or a.attributes != b.attributes or a.directives != b.directives
}

/**
 * A resource never declares the same requirement twice, see above.
 * Spec: https://osgi.github.io/osgi/core/framework.api.html#org.osgi.resource.Requirement.equals-Object-
 */
fact uniqueRequirements {
	all disj a, b : Requirement |
		requirements.a != requirements.b or a.namespace != b.namespace
		or a.filter != b.filter
}

/**
 * The capability can satisfy the requirement: they are in the same namespace
 * and the filter of the requirement, if there is one, matches the attributes of
 * the capability. Other namespaces must not add matching rules. For the
 * osgi.wiring.* namespaces the mandatory directive of the capability has to be
 * supported as well, that is added in a later step.
 */
pred satisfies[c : Capability, r : Requirement] {
	c.namespace.name = r.namespace
	all f : r.filter | c.attributes in f.matches
}

run example {
	some r : Resource | some r.capabilities and some r.requirements and some r.capabilities.attributes.entries
} for 3 Filter, 3 Dictionary, 3 Resource, 3 Capability, 2 Requirement, 2 Namespace, 4 Value, 3 Version, exactly 3 String, 3 Int
