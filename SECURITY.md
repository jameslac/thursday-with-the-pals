# Security Policy

## Supported Versions

Security fixes are applied to the latest state of the `main` branch of *Thursday with the Pals* targeting **Godot 4.7.2-stable**.

## Reporting a Vulnerability

**Please do not report security vulnerabilities through public GitHub issues.**

Instead, please report them privately using GitHub's **Private Vulnerability Reporting** feature on this repository:
1. Go to the **Security** tab of `jameslac/thursday-with-the-pals`.
2. Click **Advisories** -> **Report a vulnerability**.
3. Include a clear description of the issue, reproduction steps, and potential impact.

We will acknowledge your report as soon as possible and coordinate a fix before any public disclosure.

## Scope & Best Practices

- Never commit API keys, credentials, or `export_credentials.cfg` / `.env` files.
- Third-party Godot addons added under `res://addons/` must be reviewed by a maintainer before merging into `main`.
