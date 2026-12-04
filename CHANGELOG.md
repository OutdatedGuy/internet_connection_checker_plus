## 3.1.3

- fix: drop stale in-flight check results on cancel/resubscribe in [b91ce5e](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/b91ce5e). Thanks [@mem-5514-tahara](https://github.com/mem-5514-tahara) for [#148](https://github.com/OutdatedGuy/internet_connection_checker_plus/pull/148)
- fix: don't orphan the timer when the interval changes mid-check in [802a699](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/802a699). Thanks [@mem-5514-tahara](https://github.com/mem-5514-tahara) for [#151](https://github.com/OutdatedGuy/internet_connection_checker_plus/pull/151)
- chore: update example app to Flutter v3.50 in [57c8d99](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/57c8d99)

## 3.1.2

- fix: returning a 'Future' without 'await' inside a try block in [715e676](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/715e676)

## 3.1.1

- perf: reuse http client to prevent TLS handshake on every check in [95afc26](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/95afc26)

## 3.1.0

- feat: dispose method to free up resources in [b246b22](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/b246b22)
- docs: added notice for 3rd party package developers in [8e95e0b](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/8e95e0b)

## 3.0.1

- docs: clarify singleton instance description in InternetConnection in [4dee64a](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/4dee64a)
- refactor: internal code improvements for better performance and immutability in [09fe9a2](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/09fe9a2), [db6f1bd](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/db6f1bd), [4e6169c](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/4e6169c)

## 3.0.0

Please read the [v3 Migration Guide](MIGRATION_V3.md) for details on updating your project.

### Breaking Changes

- feat!: remove dependency on connectivity_plus in [c09b432](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/c09b432)

### Other Changes

- feat: update library to a Dart package in [4267811](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/4267811)
- feat: update default endpoints to more robust ones in [78c54ab](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/78c54ab)
- fix: 2nd and later listeners never get internet status in [2313d04](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/2313d04)
- docs: revamp readme for cleaner documentation in [dc47714](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/dc47714)
- chore: updated example app to Flutter v3.41.7 in [fd3c5e6](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/fd3c5e6)

## 2.9.1+2

- docs: fix lifecycle changes code example in [222ef0b](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/222ef0b)
- docs: update not working endpoint in [df0a004](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/df0a004)

## 2.9.1+1

- docs: added indie game support section to README in [f554493](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/f554493)

## 2.9.1

- docs: enhance README with engaging descriptions in [e9e503e](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/e9e503e)

## 2.9.0

- feat: ability to provide a custom connectivity check function in [e04ab72](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/e04ab72)
- chore: updated example app to flutter v3.35 in [d451fea](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/d451fea)
- docs: improved over-all documentation in [205cd9a](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/205cd9a)

## 2.8.0

- feat: updated [connectivity_plus](https://pub.dev/packages/connectivity_plus) dependency to v7.0.0 in [d8cf04d](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/d8cf04d)
- docs: added information about `enableStrictCheck` usage in [6fb7ed6](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/6fb7ed6)

## 2.7.2

- fix: some URIs consistently failing in [df4461c](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/df4461c)
- fix: type cast error when network changes in [3d6b56e](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/3d6b56e)
- docs: updated tested uris in [04f63cf](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/04f63cf)

## 2.7.1

- Fixed Apple Privacy Manifest File Problem in [c1e65d2](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/c1e65d2). Thanks [@SalihCanBinboga](https://github.com/SalihCanBinboga) for [#72](https://github.com/OutdatedGuy/internet_connection_checker_plus/pull/72)
- chore: updated example app to flutter v3.29 in [db3c812](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/db3c812)

## 2.7.0

- feat: flag `enableStrictCheck` to require all addresses to return success in [9edc61b](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/9edc61b)

## 2.6.0

- feat: function to change check interval duration and reset timer in [6a4ef67](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/6a4ef67). Thanks [@GenixPL](https://github.com/GenixPL) for [#63](https://github.com/OutdatedGuy/internet_connection_checker_plus/pull/63)
- chore: updated example app to flutter v3.27 in [30c8b15](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/30c8b15)

## 2.5.2

- refactor: removed unnecessary `compute` function in [33e1a55](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/33e1a55)
- chore: updated example app to Flutter 3.24 template in [93071f9](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/93071f9)
- docs: added instructions to pause internet checking when app goes to backgroud in [071dcf6](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/071dcf6)

## 2.5.1

- refactor: lowered sdk constraints to support dart 2.15 and above in [c78ef26](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/c78ef26)

## 2.5.0

- feat: use cloudflare domain for faster checks in [ffc4e84](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/ffc4e84)
- refactor: increased check interval to 10s in [2c02ba3](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/2c02ba3)
- docs: updated the tested URIs for the newer version in [6ae97e6](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/6ae97e6)

## 2.4.2

- docs: updated the default urls used for connection check in [d66ff76](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/d66ff76)

## 2.4.1

- fix(web): dart isolates not working on web platform in [fa57142](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/fa57142)

## 2.4.0

- perf: using isolates for http requests in [826a9b0](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/826a9b0)
- perf: updated default uri to use 4x less data in [3fa1ed8](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/3fa1ed8)
- chore: updated example app to Flutter 3.22 template in [a5ae1f9](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/a5ae1f9)

## 2.3.0

- chore!: updated [connectivity_plus](https://pub.dev/packages/connectivity_plus) dependency to v6.0.1 in [d2d9019](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/d2d9019)

## 2.2.0

- feat: added custom headers and success criteria function in [acec1e6](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/acec1e6). Thanks [@tatashidayat](https://github.com/tatashidayat) for [#18](https://github.com/OutdatedGuy/internet_connection_checker_plus/pull/18)
- docs: updated example app with new features in [aff81b8](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/aff81b8)

## 2.1.0

- chore!: updated [connectivity_plus](https://pub.dev/packages/connectivity_plus) dependency to v5.0.0 in [99c8726](https://github.com/OutdatedGuy/internet_connection_checker_plus/commit/99c8726)

## 2.0.0

> ### Contains Breaking Changes

- feat!: changed working logic by using `http` requests instead of `Socket` connections.
- chore: updated example app to Flutter 3.10 template.
- legal: updated licenses and added credits.
- docs: updated readme to contains new working logic.

## 1.0.1

- Updated Readme

## 1.0.0

- **BREAKING CHANGES**
  - Using `http` requests instead of `Socket` connections.
  - Replaced `InternetAddress` with `Uri`.

- **NEW FEATURES**
  - Added **_proper_** `Web` support.
  - Faster connection checks.
  - Reduced latency.

## 0.0.1

- Initial Release
- Cloned from [internet_connection_checker](https://github.com/RounakTadvi/internet_connection_checker)
- Added Web Support
