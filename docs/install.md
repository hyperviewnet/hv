# Install hv

Install `hv` on the computer where your agent runs: your laptop, a dev VM, a CI runner. Not on the computer the agent will use. That computer runs the HyperView Server, which you install from the console's Installation page.

`hv` runs on Linux, macOS and Windows, on amd64 and arm64. It is one file with no dependencies.

- [Linux and macOS](#linux-and-macos)
- [Windows](#windows)
- [From GitHub Releases](#from-github-releases)
- [Log in](#log-in)
- [Environment variables instead of `hv auth login`](#environment-variables-instead-of-hv-auth-login)
- [Updating](#updating)

## Linux and macOS

```sh
curl -fsSL https://console.hyperview.net/api/automation/cli/install.sh | sh
```

The script:

1. Detects the OS and architecture and downloads the `hv` release the console recommends for them.
2. Checks the download's SHA-256 checksum before unpacking it.
3. Installs `hv` to `/usr/local/bin/hv`, or to `~/.local/bin/hv` if `/usr/local/bin` is not writable.
4. Writes `console_url: https://console.hyperview.net` into `~/.config/hv/config.yaml` (`$XDG_CONFIG_HOME/hv/config.yaml` if that is set), keeping anything else already in the file. It never writes an API key.

It ends with `Installed hv <version> to <path>` and `Configured console: https://console.hyperview.net`.

### When hv lands in ~/.local/bin

If `/usr/local/bin` is not writable and `~/.local/bin` is not on your PATH, the installer ends with:

```
hv is in ~/.local/bin, which is not on your PATH. Run these two commands:
  export PATH="$HOME/.local/bin:$PATH"
  hv --version
Add the export line to your shell profile to keep it.
```

The `export` lasts only for the shell you run it in. To keep it, add the same line to the file your shell reads at start (`~/.bashrc`, `~/.zshrc`, `~/.profile`), then open a new shell.

MCP clients do not need `hv` on the PATH: `hv mcp install` writes the full path of the binary into the client's config.

## Windows

In PowerShell:

```powershell
irm https://console.hyperview.net/api/automation/cli/install.ps1 | iex
```

The script downloads the recommended `hv` for your architecture, checks its SHA-256 checksum, installs it to `%LOCALAPPDATA%\Programs\hv\hv.exe`, and adds that folder to your user PATH. Like the Linux and macOS script, it writes `console_url` into `%USERPROFILE%\.config\hv\config.yaml` and never writes an API key.

Open a new terminal afterwards so it sees the new PATH, then run `hv --version`.

## From GitHub Releases

Each release on the [Releases](https://github.com/hyperviewnet/hv/releases) page has six archives, a `.sha256` file beside each, and a `checksums.txt` that lists all six:

| OS | Archives | Contains |
|---|---|---|
| Linux | `hv-<version>-linux-amd64.tar.gz`, `hv-<version>-linux-arm64.tar.gz` | `hv` |
| macOS | `hv-<version>-darwin-amd64.tar.gz`, `hv-<version>-darwin-arm64.tar.gz` | `hv` |
| Windows | `hv-<version>-windows-amd64.zip`, `hv-<version>-windows-arm64.zip` | `hv.exe` |

Use `arm64` for Apple silicon Macs and ARM Linux machines, `amd64` for the rest.

### Check the archive

Download the archive and `checksums.txt` into the same folder, and in that folder run:

```sh
sha256sum -c --ignore-missing checksums.txt
```

`--ignore-missing` skips the archives you did not download. A good archive prints its name and `OK`:

```
hv-<version>-linux-amd64.tar.gz: OK
```

If it prints `FAILED`, or prints nothing, do not use the archive. Download it again.

To check one archive against its own `.sha256` file instead:

```sh
sha256sum -c hv-<version>-linux-amd64.tar.gz.sha256
```

macOS has `shasum` instead of `sha256sum`:

```sh
shasum -a 256 -c hv-<version>-darwin-arm64.tar.gz.sha256
```

On Windows, print the archive's hash in PowerShell and compare it with the first field of its `.sha256` file (the case of the letters does not matter):

```powershell
(Get-FileHash .\hv-<version>-windows-amd64.zip -Algorithm SHA256).Hash
```

### Put hv on your PATH

Linux and macOS:

```sh
tar -xzf hv-<version>-linux-amd64.tar.gz
mkdir -p ~/.local/bin
mv hv ~/.local/bin/hv
hv --version
```

If `hv --version` is not found, `~/.local/bin` is not on your PATH; see [When hv lands in ~/.local/bin](#when-hv-lands-in-localbin). To install for every user instead, move it to `/usr/local/bin` with `sudo`.

Windows: extract `hv.exe` from the zip into a folder on your PATH. The install script uses `%LOCALAPPDATA%\Programs\hv\`; if you use that folder, add it to your user PATH yourself.

### Which console a Releases binary talks to

A binary from Releases talks to `console.hyperview.net` with no configuration. To point it somewhere else, use, in order of precedence:

1. the `--console-url` flag,
2. the `HV_CONSOLE_URL` environment variable,
3. `console_url:` in `~/.config/hv/config.yaml`.

## Log in

In the console, under AI Agents, create an API key and save the secret: it is shown once. The console shows the login command with your account UUID filled in:

```sh
hv auth login --account-uuid <your account UUID>
```

`hv auth login` asks for the API key (it is not echoed). If no console is configured yet, as with a binary from Releases, it also asks for the console URL; press Enter to keep the default shown. It checks the pair against the console and saves both to `~/.config/hv/config.yaml` (mode 0600). It caches a short-lived token in `~/.config/hv/state.yaml` (mode 0600) and reuses it only for the same account, console and key; change any of the three and `hv` gets a new token.

Give the key only what `hv` needs: **Use automation**, plus **Create DesktopAgent support links** if you use `hv support`. This matters most when an AI agent holds the key. `hv auth login` warns before accepting a key with more permissions than that, and says so if the key lacks **Use automation**.

Check the credentials at any time:

```sh
hv auth status
```

| Exit code | Meaning |
|---|---|
| 0 | the credentials work |
| 2 | no credentials found |
| 3 | the console rejected them |
| 6 | the console answered with a server error |
| 7 | the console could not be reached |

`hv auth logout` removes the cached credentials.

## Environment variables instead of `hv auth login`

`hv` reads the same three settings from the environment. With `HV_ACCOUNT_UUID` and `HV_API_KEY` set, every command works without running `hv auth login`. This suits CI runners and containers, where there is no one to answer a prompt and no config file to keep.

```sh
export HV_CONSOLE_URL=https://console.hyperview.net   # optional: the default for binaries from Releases
export HV_ACCOUNT_UUID=<your account UUID>
export HV_API_KEY=<the API key secret>
hv auth status
```

Each setting is looked up on its own, in this order:

1. the flag: `--console-url`, `--account-uuid`, `--api-key`
2. the environment variable: `HV_CONSOLE_URL`, `HV_ACCOUNT_UUID`, `HV_API_KEY`
3. the config file: `~/.config/hv/config.yaml`

If you run `hv auth login` with `HV_ACCOUNT_UUID` and `HV_API_KEY` set, it uses those values and asks before writing them to the config file.

MCP clients: `hv mcp serve` reads credentials the same way. The config file works even when the client starts `hv` without your shell environment; the environment variables work for clients that pass your environment through. See [MCP](mcp.md).

## Updating

```sh
hv upgrade            # download the console's recommended hv, check its sha256, replace this one
hv upgrade --check    # only say whether this hv is current
```

`hv upgrade` needs no credentials. It replaces the binary you ran (symlinks resolved) and rewrites every skill folder `hv` installed, since the new binary carries a new copy of the skill. The binary's folder must be writable: for an install in `/usr/local/bin`, run it with `sudo` or run the install command again. `hv` never asks for higher privileges itself.

`hv session start` checks once a day whether a newer `hv` exists and says so on stderr. Exit code 10 from any command means the console no longer accepts this version: run `hv upgrade` before anything else.
