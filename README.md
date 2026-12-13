# Zed LaTeX for Intel macOS

An unofficial build of [Zed 1.32.0](https://github.com/zed-industries/zed/tree/53049128656d3c46bf910399794d78b2ae83c10e). It enables native math in Markdown preview, Jupyter Markdown cells and rich Markdown or LaTeX outputs. Use `$x^2$` for inline math and `$$x^2$$` for a centered equation. Editing a Markdown cell shows its original source.

The renderer comes from [MostlyKIGuess's Zed PR #54668](https://github.com/zed-industries/zed/pull/54668) at `61fc2c56d3a33c584bc3fd63566b6913e4b8404d`. It uses [RaTeX](https://github.com/erweixin/RaTeX/tree/7a5f242b3f7ae45ae891730f88b0a51559f20ce4) and embedded KaTeX fonts. Supported commands depend on RaTeX. The patch adapts the PR to Zed 1.32.0 and extends it to notebooks.

## Build and use

Run **Build Zed LaTeX** manually under Actions. The Intel macOS job verifies the source archive, applies `zed-latex.patch`, builds the editor and CLI with locked dependencies, and ad-hoc signs the bundle. It uses the system Git executable and compiles Metal shaders at runtime. The artifact is retained for three days.

Unpack the artifact and verify it with `shasum -a 256 -c SHA256SUMS`. Extract `Zed-LaTeX-x86_64.zip` into `~/Applications`. This build has no Apple notarization. Review its source and build logs before running it.

The notebook editor keeps the original output data, MIME alternatives, output metadata and Markdown attachments when saving. Standalone notebooks use the containing directory as their kernel working directory.

The separate application uses `~/.config/zed-latex`, `~/Library/Application Support/Zed-LaTeX` and its own instance port. It has no automatic updates. Both editors can see the same Jupyter kernels. Avoid editing the same file concurrently.

## Source and licenses

The artifact includes the upstream source archive, patch, packaging helpers and workflow. Apply the patch at the root of the extracted source using `git apply /path/to/zed-latex.patch`. The workflow specifies the toolchain, build options and packaging steps. All Cargo dependencies are pinned in the patched lockfile.

This work is distributed under GPL-3.0-or-later. Upstream components retain their respective licenses. The bundle contains license notices, including the KaTeX fonts' SIL Open Font License. Zed is a project of Zed Industries. This build is independent.
