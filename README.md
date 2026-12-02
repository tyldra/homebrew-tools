# tyldra Homebrew tools

> How do I install tyldra's tools with Homebrew?

## Catalog

| Tool | Kind | What it does | Install |
| --- | --- | --- | --- |
| [Keynook](https://github.com/tyldra/keynook) | Command line | Keeps API keys in the system's secret store, on macOS and Linux | `brew install tyldra/tools/keynook` |
| [Chargectl](https://github.com/tyldra/chargectl) | App | Battery charge limits for Apple Silicon MacBooks | `brew install --cask tyldra/tools/chargectl` |

Either command adds this tap the first time.

<details>
<summary>Updates</summary>

`brew upgrade` keeps `keynook` up to date like anything else from Homebrew, and
Keynook also runs it for itself unless you turn that off. Chargectl updates
itself, so `brew upgrade` leaves it alone unless you name it. Both also say when
a new version is out.

</details>

<details>
<summary>Formulas and casks</summary>

Command-line tools are formulas and apps are casks, so `keynook` installs
without `--cask` and `chargectl` with it.

</details>

This repository does not accept issues or pull requests; see
[CONTRIBUTING.md](CONTRIBUTING.md). Report security problems privately as
[SECURITY.md](SECURITY.md) describes.

## License

Apache-2.0, as [LICENSE](LICENSE) states.
