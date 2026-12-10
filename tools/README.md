# Tools

The programs in this directory are described in the repository maintainer
guides under [docs/maintainer](../docs/maintainer):

- [Tools and scripts reference](../docs/maintainer/reference/tools-and-scripts.md):
  the purpose, interface, exit status, and callers of every tool.
- [Build and install verification gates](../docs/maintainer/concepts/verification-gates.md)
  and [Run the verification gates](../docs/maintainer/procedures/run-verification-gates.md):
  the make targets that run `check_deps.bash`, `check_env.bash`, and
  `audit_module_deps.bash`.
- [Verify a fix against an installed tree](../docs/maintainer/procedures/verify-fix-against-installed-tree.md):
  `verify_fix_build.bash` and `pv_snapshot.bash`.
- [Add or bump a module](../docs/maintainer/procedures/add-or-bump-module.md):
  `update-release.bash check`.

Agents follow the procedures in `docs/procedures/`:
[`upstream-fix-verification-procedure.md`](../docs/procedures/upstream-fix-verification-procedure.md)
uses `verify_fix_build.bash` and `pv_snapshot.bash`, and
[`module-bump-procedure.md`](../docs/procedures/module-bump-procedure.md)
uses `update-release.bash`.
