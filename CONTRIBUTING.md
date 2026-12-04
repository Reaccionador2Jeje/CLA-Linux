# Contributing

- Keep edition packages in `distributions/<edition>/packages.list`.
- Keep shared packages in `config/package-lists/caldrix-common.list.chroot`.
- Never commit credentials, private keys, personal data or production endpoints.
- Explain package additions and purpose in pull requests.
- Run `bash ./scripts/validate.sh` before submitting changes.
- Treat images as experimental until boot and installation tests pass on both architectures.

Respect Debian and upstream package licenses. Use original project branding or assets with compatible licenses. Do not imply endorsement by any third-party organization.
