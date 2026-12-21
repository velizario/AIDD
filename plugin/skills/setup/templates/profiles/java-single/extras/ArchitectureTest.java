// Move this file to src/test/java/<base-package>/architecture/ArchitectureTest.java
// and replace BASE_PACKAGE below with the service's real base package.
// Start with the rules that already pass; add stricter rules as the code is cleaned up.
// Requires the archunit-junit5 test dependency (see pom-snippets.xml).

package BASE_PACKAGE.architecture;

import com.tngtech.archunit.core.importer.ImportOption;
import com.tngtech.archunit.junit.AnalyzeClasses;
import com.tngtech.archunit.junit.ArchTest;
import com.tngtech.archunit.lang.ArchRule;

import static com.tngtech.archunit.library.Architectures.layeredArchitecture;
import static com.tngtech.archunit.library.GeneralCodingRules.NO_CLASSES_SHOULD_ACCESS_STANDARD_STREAMS;
import static com.tngtech.archunit.library.GeneralCodingRules.NO_CLASSES_SHOULD_USE_FIELD_INJECTION;
import static com.tngtech.archunit.library.GeneralCodingRules.NO_CLASSES_SHOULD_USE_JAVA_UTIL_LOGGING;
import static com.tngtech.archunit.library.dependencies.SlicesRuleDefinition.slices;

@AnalyzeClasses(packages = "BASE_PACKAGE", importOptions = ImportOption.DoNotIncludeTests.class)
class ArchitectureTest {

    // Controllers are entry points; services hold business logic; repositories handle persistence.
    // TODO: adjust the package names to match this service's layout.
    @ArchTest
    static final ArchRule layers_are_respected = layeredArchitecture()
            .consideringOnlyDependenciesInLayers()
            .layer("Controller").definedBy("..controller..")
            .layer("Service").definedBy("..service..")
            .layer("Repository").definedBy("..repository..")
            .whereLayer("Controller").mayNotBeAccessedByAnyLayer()
            .whereLayer("Service").mayOnlyBeAccessedByLayers("Controller")
            .whereLayer("Repository").mayOnlyBeAccessedByLayers("Service");

    // No dependency cycles between top-level packages.
    @ArchTest
    static final ArchRule no_package_cycles = slices()
            .matching("BASE_PACKAGE.(*)..")
            .should().beFreeOfCycles();

    // Constructor injection only.
    @ArchTest
    static final ArchRule no_field_injection = NO_CLASSES_SHOULD_USE_FIELD_INJECTION;

    // Use SLF4J, not System.out/err or java.util.logging.
    @ArchTest
    static final ArchRule no_standard_streams = NO_CLASSES_SHOULD_ACCESS_STANDARD_STREAMS;

    @ArchTest
    static final ArchRule no_java_util_logging = NO_CLASSES_SHOULD_USE_JAVA_UTIL_LOGGING;
}
