# dotfiles

Personal dotfiles managed by [chezmoi](https://www.chezmoi.io). They need only Git and
chezmoi, and run on macOS, Linux, WSL and Windows.

## Install

Preview first, because applying overwrites the files listed by `chezmoi managed`.

```bash
chezmoi init --ssh jeremyspofford/dotfiles
```

```bash
chezmoi diff
```

```bash
chezmoi apply
```

To update later, run `chezmoi update`.

## Machine-only settings

These files are read if they exist and are never changed by this repository.

| File | For |
|---|---|
| `~/.gitconfig` | Git identity and credentials. Created once if missing |
| `~/.zshrc.local`, `~/.bashrc.local`, `~/.commonrc.local`, `~/.aliases.local` | Shell settings |
| `~/.config/dotfiles/domain` | One word: `personal`, `work` or `client`. Loads `~/.config/dotfiles/aliases/<word>.zsh` |

## More

- [Specification](docs/spec/README.md)
- [State](STATE.md) and [known gaps](docs/inventory/GAPS.md)
- Test: `bash tests/apply.sh`. It uses a throwaway home.
