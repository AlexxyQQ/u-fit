# 0001. Generate projects from the starter

The root Flutter project is the source for the project brick. Dart, YAML and
Gradle stay valid in this source tree by using standalone `brick:if`,
`brick:unless`, `brick:end`, and `brick:repo-only` directives. Mason
generation turns them into optional sections or omits repo-only steps. Other
delimiters protect GitHub Actions expressions and other literal template syntax.
Run `rps brick` before generating a project.

The feature brick computes plural names and full paths before rendering.
An empty rendered path omits an optional file. Keep API paths relative because
they resolve against a base URL that ends in a slash. Route paths start with a
slash. Hooks preserve existing translations and use examples for local config.
The generated Android package declaration and activity path must agree.

Feature route registration currently depends on source formatting. The
[route registration issue](https://github.com/AlexxyQQ/ultima_companion/issues/6)
tracks replacing line matching with a syntax-aware edit.


Run the incremental builder against its cached asset graph when inputs change.
A generated registry can depend on declarations across multiple features, so
a restriction based solely on output filenames could leave that registry
stale. The changed-files command records a checkpoint only after a successful
build of stable inputs.
