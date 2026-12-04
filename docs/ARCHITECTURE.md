# Architecture

## Principles
- Debian Stable as common upstream base.
- Independent ISO artifacts for Desktop, Server and Kiosk.
- Shared base packages and separate edition profiles.
- Automated validation and explicit release testing.
- No hidden remote administration or telemetry by default.
- Vendor-neutral design for organizations across industries.

## Image pipeline
1. Select edition and architecture.
2. Validate package profile.
3. Configure Debian Live-Build.
4. Build live filesystem and hybrid ISO.
5. Generate SHA-256 checksum.
6. Test boot and installation in disposable VMs before release.

## CALDRIX Central (planned)
Future components may include FastAPI, PostgreSQL, OIDC integration, signed update metadata, explicit device enrollment, role-based access control and audit events. Do not enable arbitrary remote shell execution or silent software installation.
