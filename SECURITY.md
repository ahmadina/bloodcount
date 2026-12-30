# Security

Please report a vulnerability privately, through **Security > Report a vulnerability** on GitHub, and not in a public issue.

bloodcount is meant to be safe to run on a repository you do not trust. It runs `git` with `core.fsmonitor` and `log.showSignature` turned off, because a repository's own config can use them to start a program. It does not follow symbolic links when weighing folders, and it removes control characters from the folder name it prints.

Blood itself is pre-alpha, and its ownership checker has known gaps.
