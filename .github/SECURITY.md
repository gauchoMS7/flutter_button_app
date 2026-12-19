# Security Policy

## Supported Versions

Security updates are currently applied only to the latest active version of this project. Older versions and unmaintained branches are not supported.

| Version | Supported          |
| ------- | ------------------ |
| 1.0.x   | :white_check_mark: |
| < 1.0.0 | :x:                |

## Reporting a Vulnerability

**Please do not report security vulnerabilities through public GitHub Issues or Pull Requests.**

If you discover a security vulnerability in this repository (including issues in the Flutter/Dart source code, `android/` build configurations, or `pubspec.yaml` dependencies), please report it privately using one of the following method:

* **GitHub Private Vulnerability Reporting (Preferred):** Navigate to the **Security** tab of this repository, select **Advisories**, and click **Report a vulnerability**.

### What to Include in Your Report

To help triage and resolve the issue quickly, please include:
* A clear description of the vulnerability and its potential impact.
* Affected components, file paths (e.g., `lib/`, `android/`, `pubspec.yaml`), or commit hashes.
* Step-by-step instructions to reproduce the issue.
* Any relevant proof-of-concept (PoC) code, screenshots, or build logs (ensure all personal data and secrets are redacted).

## Response Timeline

This project is currently maintained by a single developer, so responses are handled on a best-effort basis:

* **Initial Acknowledgment:** Within **3–5 business days** of receiving a report.
* **Triage & Assessment:** Within **10 business days**, including confirmation of whether the report is accepted or declined.
* **Remediation & Disclosure:** Fix timelines depend on severity and complexity. Updates will be communicated directly in the private report thread.

## Coordinated Disclosure & Safe Harbor

* Please allow a reasonable window (typically **90 days**) for a fix to be developed and released before publicly disclosing any vulnerability details.
* We will not pursue legal action against security researchers who act in good faith, avoid accessing or modifying data that does not belong to them, and follow the reporting guidelines outlined above.

## Out of Scope

The following are generally considered out of scope for this security policy:
* Non-security bugs or UI/UX issues (please open a standard GitHub Issue for those).
* Harmless local build warnings from Gradle or Java tooling (e.g., JVM restricted method warnings).
* Vulnerabilities in outdated, unsupported versions of Flutter, Android SDK, or third-party dependencies that have already been patched in newer releases.