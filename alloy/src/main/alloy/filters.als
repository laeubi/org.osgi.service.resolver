/**
 * Filters on the attributes of capabilities.
 *
 * Spec: https://osgi.github.io/osgi/core/framework.module.html#framework.module.filtersyntax
 *
 * Filter values are typed (see values.als): converting the string of a filter
 * into the type of the compared attribute is a concern of whoever builds the
 * filter, not of the model.
 */
module filters

open values
open resources

/** A filter matches a set of capabilities, defined by the facts below. */
abstract sig Filter {
	matches : set Capability
}

/** A filter combining other filters, the grammar requires at least one operand. */
abstract sig Composite extends Filter {
	operands : some Filter
}

/** All operands must match. */
sig And extends Composite {}

/** At least one operand must match. */
sig Or extends Composite {}

/** Matches if the operand does not match. */
sig Not extends Filter {
	operand : one Filter
}

/** A filter that looks at a single attribute. */
abstract sig Comparison extends Filter {
	attribute : one String
}

/** {@code (attr=*)}: the capability has the attribute. */
sig Present extends Comparison {}

/** A comparison of the attribute with a value. */
abstract sig Compare extends Comparison {
	value : one Value
}

/** {@code (attr=value)} */
sig Equal extends Compare {}

/** {@code (attr>=value)}: the attribute is greater or equal to the value. */
sig GreaterEq extends Compare {}

/** {@code (attr<=value)}: the attribute is less or equal to the value. */
sig LessEq extends Compare {}

/** A filter is a finite tree. */
fact acyclic {
	no f : Filter | f in f.^(operands + operand)
}

/**
 * The value of an attribute, none if the capability does not have the attribute.
 * A comparison with a missing attribute is false.
 */
fun attr[c : Capability, f : Comparison] : lone Value {
	c.attributes[f.attribute]
}

fact semantics {
	all f : And, c : Capability | c in f.matches iff all g : f.operands | c in g.matches
	all f : Or, c : Capability | c in f.matches iff some g : f.operands | c in g.matches
	all f : Not, c : Capability | c in f.matches iff c not in f.operand.matches
	all f : Present, c : Capability | c in f.matches iff some attr[c, f]
	all f : Equal, c : Capability | c in f.matches iff some v : attr[c, f] | equal[v, f.value]
	all f : GreaterEq, c : Capability | c in f.matches iff some v : attr[c, f] | lessOrEqual[f.value, v]
	all f : LessEq, c : Capability | c in f.matches iff some v : attr[c, f] | lessOrEqual[v, f.value]
}

run example {
	some f : And, c : Capability | c in f.matches and some f.operands
} for 4 Filter, 3 Resource, 3 Capability, 3 Requirement, 2 Namespace, 4 Value, 3 Version, exactly 3 String, 3 Int
