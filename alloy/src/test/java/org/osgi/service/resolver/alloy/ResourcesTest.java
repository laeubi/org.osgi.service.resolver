package org.osgi.service.resolver.alloy;

import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.Test;

public class ResourcesTest {

	static final AlloyModel	MODEL	= new AlloyModel("resources");

	static final String		SCOPE	= "for 4 Resource, 4 Capability, 3 Requirement, 2 Namespace, 4 Value, 3 Version, exactly 3 String, 3 Int";

	@AfterAll
	static void allCommandsCovered() {
		MODEL.assertAllCommandsCovered();
	}

	@Test
	void exampleHasInstance() {
		MODEL.assertSatisfiable("example");
	}

	@Test
	void identicalCapabilitiesInOneResourceAreTheSame() {
		MODEL.assertSnippetUnsatisfiable("""
			run { some disj a, b : Capability |
				capabilities.a = capabilities.b and a.namespace = b.namespace
					and a.attributes = b.attributes and a.directives = b.directives
			} %s
			""".formatted(SCOPE));
	}

	@Test
	void identicalCapabilitiesInDifferentResourcesExist() {
		MODEL.assertSnippetSatisfiable("""
			run { some disj a, b : Capability |
				capabilities.a != capabilities.b and a.namespace = b.namespace
					and a.attributes = b.attributes and a.directives = b.directives
			} %s
			""".formatted(SCOPE));
	}

	@Test
	void capabilityWithoutAttributesExists() {
		MODEL.assertSnippetSatisfiable("""
			run { some c : Capability | no c.attributes } %s
			""".formatted(SCOPE));
	}

	@Test
	void attributeNameHasOneValue() {
		MODEL.assertSnippetHolds("""
			check { all c : Capability, n : String | lone c.attributes[n] } %s
			""".formatted(SCOPE));
	}

	@Test
	void requirementsAreFoundInTheirResource() {
		MODEL.assertSnippetHolds("""
			check { all q : Requirement | q in requirementsIn[declaringResource[q], q.namespace] } %s
			""".formatted(SCOPE));
	}

	@Test
	void resourceLookupFindsDeclaredCapabilities() {
		MODEL.assertSnippetHolds("""
			check { all c : Capability | c in capabilitiesIn[declaringResource[c], c.namespace] } %s
			""".formatted(SCOPE));
	}

	@Test
	void capabilitiesDifferingInDirectivesAreDistinct() {
		MODEL.assertSnippetSatisfiable("""
			run { some disj a, b : Capability |
				capabilities.a = capabilities.b and a.namespace = b.namespace
					and a.attributes = b.attributes and a.directives != b.directives
			} %s
			""".formatted(SCOPE));
	}

	@Test
	void identicalRequirementsInOneResourceAreTheSame() {
		MODEL.assertSnippetUnsatisfiable("""
			run { some disj a, b : Requirement |
				requirements.a = requirements.b and a.namespace = b.namespace
					and a.attributes = b.attributes and a.directives = b.directives
			} %s
			""".formatted(SCOPE));
	}

	@Test
	void requirementsDifferingInDirectivesAreDistinct() {
		MODEL.assertSnippetSatisfiable("""
			run { some disj a, b : Requirement |
				requirements.a = requirements.b and a.namespace = b.namespace
					and a.attributes = b.attributes and a.directives != b.directives
			} %s
			""".formatted(SCOPE));
	}

	@Test
	void capabilityHasExactlyOneResource() {
		MODEL.assertSnippetHolds("""
			check { all c : Capability | one capabilities.c } %s
			""".formatted(SCOPE));
	}

	@Test
	void resourceWithoutCapabilitiesAndRequirementsExists() {
		MODEL.assertSnippetSatisfiable("""
			run { some r : Resource | no r.capabilities and no r.requirements } %s
			""".formatted(SCOPE));
	}
}
