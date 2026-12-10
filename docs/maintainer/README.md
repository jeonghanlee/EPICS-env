# Maintainer and Operations Documentation

This directory holds repository maintenance, IOC operations, patch carry,
and verification suite guides kept in the repository outside the published
EPICS-env mdBook site. For the user-facing architecture, installation, and
example guide, see [docs/src](../src/introduction.md) or
<https://jeonghanlee.github.io/EPICS-env/>. For release and module-bump
workflow procedures, see [docs/procedures](../procedures).

## Concepts

- [Module set and dependencies](concepts/module-set.md)
- [Shared library identity](concepts/shared-library-identity.md)
- [Build and install verification gates](concepts/verification-gates.md)
- [Upstream patch carry](concepts/upstream-patch-carry.md)

## Procedures

### IOC operations

- [Run an IOC from installed modules](procedures/run-ioc-from-installed-modules.md)
- [Run an IOC with modules outside the installed tree](procedures/run-ioc-with-outside-modules.md)
- [Load common iocsh fragments in an IOC](procedures/load-common-iocsh-fragments.md)

### Repository maintenance and patches

- [Add or bump a module](procedures/add-or-bump-module.md)
- [Carry an upstream fix as a patch](procedures/carry-upstream-fix.md)
- [Add a module site patch](procedures/add-module-site-patch.md)
- [Add the site modules to an installed tree](procedures/add-site-modules.md)

### Verification

- [Verify a fix against an installed tree](procedures/verify-fix-against-installed-tree.md)
- [Run the verification gates](procedures/run-verification-gates.md)
- [Run the fragment verification suite](procedures/run-fragment-verification-suite.md)
- [Run the loader verification suite](procedures/run-loader-verification-suite.md)

## Reference

- [Common iocsh fragment macros](reference/common-iocsh-fragment-macros.md)
- [Tools and scripts reference](reference/tools-and-scripts.md)
