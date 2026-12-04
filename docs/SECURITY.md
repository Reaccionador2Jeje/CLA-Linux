# Security design

Before production consideration, CALDRIX Linux requires threat modelling and independent review, Secure Boot validation, least-privilege defaults, AppArmor profiles, verified package metadata, signing-key rotation, encrypted-storage tests, privacy review and auditable recovery procedures.

CALDRIX Central must use strong device identity and mutual authentication or an equivalent design. It must not expose a general-purpose remote shell.
