# Contributing

Issues and pull requests are welcome.

Before submitting a change:

1. Keep the runtime dependency-free and compatible with Windows PowerShell 5.1.
2. Parse every changed `.ps1` file with the PowerShell parser.
3. Explain any change to privilege level, task identity, filesystem permissions, package source, or command-line flags.
4. Update the threat-model table when a new trust boundary is introduced.
5. Never commit credentials, machine-specific identifiers, or real user logs.

For vulnerabilities, follow [SECURITY.md](SECURITY.md) instead of opening a public issue.
