# Change Log

## [1.1.3.1] (the-achieve-project fork)

- Updated detection rules and fixtures from upstream on 2026-09-23 (matomo-org/device-detector@aa4f41b)
- Synced OS names, families, desktop OSes and Fire/Lineage OS version mappings; new `rake update_os_tables` task regenerates them from upstream
- Fix loading device regexes with numeric brand keys (e.g. `8848`)
- `MATOMO_CHECKOUT` env var overrides the upstream checkout location for the update tasks
- Ported Matomo's parsing logic so all 43,178 upstream fixtures pass: client hints header parsing (`ClientHints::factory`), OS detection with client hints, the browser client-hint merge, the client parser chain with app hints, the device parser chain (HbbTV/SmartTvA, Shell TV, notebook, console, car, camera, media player, mobile) with user agent restore from client hints, vendor fragments and the `parseDevice` post-processing rules (e.g. KaiOS devices are feature phones, ThinOS devices are Dell)
- Synced device brands, browser names, mobile-only browsers and client hint name mappings; new `rake update_device_tables`, `update_browser_tables` and `update_tables` tasks regenerate them
- `DeviceDetector#user_agent` now returns the user agent as given; the client-hint restored user agent is only used internally by the OS and device parsers
- `DeviceDetector::ClientHint` mirrors Matomo's `ClientHints` (`model`, `platform`, `platform_version`, `ua_full_version`, `brand_list`, `app`, `form_factors`, `mobile?`); the old derived helpers (`browser_name`, `os_name`, `os_short_name`, ...) are gone
- `DeviceDetector::Device#brand` no longer falls back to vendor fragments; `DeviceDetector#device_brand` does, as Matomo does

## [1.1.3]

- Updated detection rules from upstream on 2024-06-25 ([#124](https://github.com/podigee/device_detector/pull/124))

## [1.1.2]

- Updated detection rules from upstream on 2023-11-27

## [1.1.1]

- Updated detection rules from upstream on 2023-07-01
- Fix issue when user agent is nil ([#104](https://github.com/podigee/device_detector/issues/104))
- Fix issue when user agent is not UTF-8 encoded ([#105](https://github.com/podigee/device_detector/issues/105), [#106](https://github.com/podigee/device_detector/issues/106))
- Improve device brand name detection

## [1.1.0]

- Updated detection rules from upstream on 2022-12-09
- Add support for client hints in header
- Changed the minimum required Ruby version (>= 2.7.5)

## [1.0.7]

- Updated detection rules from upstream on 2022-02-17
- Fixes Ruby warnings when compiling RegExes ([#89](https://github.com/podigee/device_detector/issues/89), [#91](https://github.com/podigee/device_detector/issues/91))

## [1.0.6]

- Updated detection rules from upstream on 2021-10-28

## [1.0.5]

- Updated detection rules from upstream on 2020-10-06

## [1.0.4]

- Updated detection rules from upstream on 2020-06-23
- [Issue #69](https://github.com/podigee/device_detector/issues/69): Performance: RegExp definitions are only loaded once.
- [Issue #74](https://github.com/podigee/device_detector/issues/74): Development: Added Rubocop

## [1.0.3]

- Updated detection rules from upstream on 2019-12-09

## [1.0.2]

- Updated detection rules from upstream on 2019-08-05

## [1.0.1]

- Updated detection rules from upstream on 2018-04-27

## [1.0.0]

- Boom! The 1.0.0 has landed :)

## [0.9.0]

- Preparing for the 1.0.0 release. This version (with minor bumps) will be promoted to 1.0.0 once the release has been proven stable
- Updated regex files from upstream
- Updated test fixtures from upstream

## [0.8.2]

- Added device brand support. Thanks to [dnswus](https://github.com/dnswus)

## [0.8.1]

- Added Instacast detection rules
- Updated test fixtures

## [0.8.0]

- Added a better and more robust device detection. Thanks to [skaes](https://github.com/skaes)
- Added test fixture from the piwik project

## [0.7.0]

- [Issue #8](https://github.com/podigee/device_detector/issues/8) Fixed Mac OS X full version format. Thanks to [aaronchi](https://github.com/aaronchi) for reporting

## [0.6.0]

- [Issue #7](https://github.com/podigee/device_detector/issues/7) Fixed missing name extraction from regexp. Thanks to [janxious](https://github.com/janxious) for reporting
- Optimized performance of name and version extraction, by using the built-in memory cache
- Move specs from RSpec to the more lightweight Minitest

## [0.5.1]

- Added the minimum required Ruby version (>= 1.9.3)

## [0.5.0]

- Added rake task for automatic generation of supported and detectable clients and devices
- Updated detection rules
- Fixed device type detection, when type is specified on top level of a nested regex
