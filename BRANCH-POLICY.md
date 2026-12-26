# Branch Policy: `copier-extended`

## Do not rebase this branch

**This branch must not be rebased onto `main` or any other branch.**

Copier records the commit of the template in each generated project's `.copier-answers.yml`, and `copier update` checks that commit out again.
A rebase rewrites it, and every project generated from it loses the ability to update.

## What this branch is

`copier-extended` is `main` plus developer infrastructure, in both the repository root and `copier/template/`:

- `Makefile`, the build workflow driver, using `uv run cmake`.
- `pyproject.toml`, the Python development dependencies.
- `cmake/`, local toolchain files for choosing a compiler.
- GitHub workflows for CodeQL, OSSF Scorecard and Doxygen.
- A coverage target in `CMakeLists.txt`.
- A post-generation formatting task, `copier/format_project.sh`.
- An `_src_path` that points at this fork instead of `bemanproject/exemplar`.

The template itself is upstream's, so keep the additions as new files where possible.

## Updating from upstream

Merge `main`, which is kept equal to `upstream/main`:

```bash
git switch copier-extended
git merge main
./copier/check_copier.sh
```

The root and the output of `copier/template/` must stay identical, so a change to one of the added files is made in both places.

## Updating a generated project

The extended template is on this branch and in no tag, so the branch has to be named:

```bash
make copier-update
# or, where there is no Makefile yet
uvx copier update --trust --vcs-ref=copier-extended
```

A project whose `_src_path` is a local path needs it changed to `https://github.com/steve-downey/exemplar.git` first, and that change committed.

## Adding the template to an existing project

From a clean checkout on a new branch:

```bash
uvx copier copy --trust --vcs-ref=copier-extended \
    https://github.com/steve-downey/exemplar.git .
```

Review every file Copier offers to overwrite.
The formatting task does not run in an existing repository.
