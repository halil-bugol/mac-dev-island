# Security Policy

## Supported Versions

MacDevIsland is currently early-stage software. Security fixes are applied to the default branch first.

| Version | Supported |
| --- | --- |
| `main` | Yes |
| Released versions | Best effort |

## Reporting a Vulnerability

Please do not open a public issue for sensitive security reports.

If a private security advisory option is available on the repository, use it. Otherwise, contact the maintainer through the least public channel listed on the project profile or repository.

Include:

- A clear description of the issue.
- Steps to reproduce.
- Affected macOS version and app version or commit.
- Any logs or screenshots that help explain the impact.

## Scope

Useful reports may include:

- Unsafe shell command behavior.
- Unexpected access to local files or paths.
- Privilege, permission, or sandboxing concerns.
- Issues that could expose sensitive local developer information.

MacDevIsland runs local developer commands by design, so reports should focus on behavior that is surprising, unsafe, or exploitable beyond the expected local workflow.
