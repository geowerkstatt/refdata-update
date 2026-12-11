# Changelog

All notable changes to this project are documented in this file. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added

- A run with failures is retried up to 4 times, 15 minutes apart, so a short outage of a source does not keep the old data until the next scheduled run. A configuration error (no sources file, no YAML list, no readable `ilidata.xml`) ends with exit code 2 and is not retried.
- The image `ghcr.io/geowerkstatt/refdata-update` keeps the reference data of an INTERLIS validation current. It fetches the sources listed in `/config/sources.yaml` into `/refdata`, once on start and then on a cron schedule (`REFDATA_UPDATE_SCHEDULE`, daily at 01:00 by default, in the time zone `TZ`). A source is either a single file or an archive whose listed entries are unpacked, each archive downloaded once per run. A file is only replaced once the new one is complete and looks like an INTERLIS transfer, so a failed download keeps the last state. The container reports itself unhealthy once no run has succeeded for `REFDATA_UPDATE_MAX_AGE_HOURS` (36 by default).

### Changed

- The container runs as UID/GID `1234`, not as `root`, and works with a read-only root filesystem if `/tmp` stays writable (`tmpfs: [/tmp]` in Compose, an `emptyDir` in Kubernetes). The directory mounted at `/refdata` must be writable for UID/GID `1234`. To upgrade from v1, run `chown -R 1234:1234` on that directory once, because v1 wrote its files as `root`. Docker Desktop on Windows and macOS does not need this, and in Kubernetes `fsGroup: 1234` on the pod does it.
- The start run no longer holds back the schedule: it runs in the background, and the crontab is checked before the start. `SIGTERM` now reaches supercronic as PID 1, so a stop no longer waits for the full grace period.
- A destination must be a path that the `ilidata.xml` in `/refdata` lists. Any other destination is not fetched and counts as a failure, because ilivalidator reads reference data only through the ids of that index; without a readable `ilidata.xml` in `/refdata` a run stops.
