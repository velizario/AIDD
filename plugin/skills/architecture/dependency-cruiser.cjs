// Copy to .dependency-cruiser.cjs in the root of a TypeScript or JavaScript repo and adapt the marked parts.
// Every rule needs a reason someone can read when it fails.
const TESTS = "(^|/)(tests?|e2e|__tests__)/|[.](test|spec)[.][cm]?[jt]sx?$";

module.exports = {
  forbidden: [
    {
      name: "no-cycles",
      comment: "Parts that need each other can't be understood, tested or changed alone. Move what both need to a third place.",
      severity: "error",
      from: {},
      to: { circular: true, viaOnly: { dependencyTypesNot: ["type-only"] } },
    },
    {
      name: "no-tests-in-app-code",
      comment: "Code that runs for users must not depend on test code.",
      severity: "error",
      from: { pathNot: TESTS },
      to: { path: TESTS },
    },
    // ADAPT: the direction in which this repo's layers may depend on each other, from docs/architecture.md.
    // Example: business rules know nothing about pages, components or the database.
    // {
    //   name: "rules-stand-alone",
    //   comment: "Business rules are shared by server and browser and tested without either.",
    //   severity: "error",
    //   from: { path: "^src/domain/" },
    //   to: { path: "^src/(routes|components|server)/" },
    // },
  ],
  options: {
    doNotFollow: { path: "node_modules" },
    exclude: { path: "(^|/)(dist|build|coverage)/" },
    tsPreCompilationDeps: true,
    // ADAPT: the tsconfig that holds the path aliases, if the repo uses any.
    // tsConfig: { fileName: "tsconfig.json" },
  },
};
