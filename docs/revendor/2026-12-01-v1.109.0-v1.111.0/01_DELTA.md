Delta: LibKa0s v1.109.0 -> v1.111.0 (span: v1.109.0 v1.111.0)

The v1.124.0 re-vendor wrote this bundle (RV124-KC of Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`). Its 3h walk found two tags this addon vendored without a bundle:

```sh
horizon=$(ls -1 docs/revendor | sort | head -1 | cut -c1-10)   # 2026-08-25
# the audit's walk over libs/LibKa0s and tests/_kit, plus the CLAUDE.md commits that roll the line,
# minus the tags named by existing bundles (wow-revendor-libka0s 3h)
```

Output: `v1.109.0` and `v1.111.0`.

- v1.109.0: vendored in `113d545` ("FU-RV-KC: Re-vendor LibKa0s v1.109.0 (kit revision 59)"), with the re-cut files re-copied in `0c911f2`.
- v1.111.0: vendored in `62a1398` ("SRC-KC-01: Re-vendor LibKa0s v1.111.0 (kit revision 60)").
