<div align="center">

# asdf-c3x [![Build](https://github.com/carnei-ro/asdf-c3x/actions/workflows/build.yml/badge.svg)](https://github.com/carnei-ro/asdf-c3x/actions/workflows/build.yml) [![Lint](https://github.com/carnei-ro/asdf-c3x/actions/workflows/lint.yml/badge.svg)](https://github.com/carnei-ro/asdf-c3x/actions/workflows/lint.yml)

[c3x](https://c3x.dev/docs/) plugin for the [asdf version manager](https://asdf-vm.com).

</div>

# Contents

- [Dependencies](#dependencies)
- [Install](#install)
- [Contributing](#contributing)
- [License](#license)

# Dependencies

- `bash`, `curl`, `tar`, `git`, and [POSIX utilities](https://pubs.opengroup.org/onlinepubs/9699919799/idx/utilities.html).
- `sha256sum` or `shasum` (optional): used to verify the downloaded release against its published checksum.
- `GITHUB_API_TOKEN` (optional): set this environment variable to avoid GitHub API rate limits when listing versions.

Supported platforms: macOS and Linux, on `amd64` and `arm64`.

# Install

Plugin:

```shell
asdf plugin add c3x
# or
asdf plugin add c3x https://github.com/carnei-ro/asdf-c3x.git
```

c3x:

```shell
# Show all installable versions
asdf list-all c3x

# Install specific version
asdf install c3x latest

# Set a version globally (on your ~/.tool-versions file)
asdf global c3x latest

# Now c3x commands are available
c3x --version
```

Check [asdf](https://github.com/asdf-vm/asdf) readme for more instructions on how to
install & manage versions.

# Contributing

Contributions of any kind welcome! See the [contributing guide](contributing.md).

[Thanks goes to these contributors](https://github.com/carnei-ro/asdf-c3x/graphs/contributors)!

# License

See [LICENSE](LICENSE) © [Leandro Carneiro](https://github.com/carnei-ro/)
