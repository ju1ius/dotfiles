## Reauirements

Install [mise](https://mise.jdx.dev).

```sh
sudo apt install -y extrepo
sudo extrepo enable mise
sudo apt update
sudo apt install -y mise
```

## Install

```sh
git clone git@github.com:ju1ius/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./install
```

`./install` runs `mise bootstrap`, which installs the apt packages
(prompts for sudo), clones the repos, applies the dotfiles,
then installs the tools from `mise/config.toml`.
Extra arguments are passed through (e.g. `./install --dry-run`,
`./install --only dotfiles`).

Before removing an entry from `mise.toml`, run `mise dot unapply <target>`
so mise removes what it deployed.

## Updating

- tools: `mise up`
- apt packages: `mise bootstrap packages upgrade` (or plain `apt upgrade`)
