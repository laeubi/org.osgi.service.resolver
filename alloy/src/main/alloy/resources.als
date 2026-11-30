/**
 * Resources, capabilities and requirements.
 *
 * This is the structure only, matching and resolution are added in later steps.
 *
 * Spec: https://osgi.github.io/osgi/core/framework.resource.html (6.1 Introduction, 6.2 Resources, 6.3 Namespaces)
 */
module resources

open values

/**
 * A namespace defines the semantics of the attributes and directives of the
 * capabilities and requirements living in it.
 * The API identifies a namespace by a string, here it is an atom so that
 * specific namespaces can extend it later.
 */
sig Namespace {}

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
	attributes : String -> lone Value,
	directives : String -> lone String
}

/**
 * A requirement lives in a namespace.
 * Requirement attributes have no specified semantics and are considered extra
 * user defined information, but they are part of the identity of a requirement.
 */
sig Requirement {
	namespace : one Namespace,
	attributes : String -> lone Value,
	directives : String -> lone String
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

/** The requirements the resource declares in the namespace. */
fun requirementsIn[r : Resource, ns : Namespace] : set Requirement {
	r.requirements & namespace.ns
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
		or a.attributes != b.attributes or a.directives != b.directives
}

run example {
	some r : Resource | some r.capabilities and some r.requirements and some r.capabilities.attributes
} for 3 Resource, 3 Capability, 2 Requirement, 2 Namespace, 4 Value, 3 Version, exactly 3 String, 3 Int
