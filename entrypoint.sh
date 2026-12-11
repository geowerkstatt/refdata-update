#!/bin/sh
# Refreshes the reference data once on start, then on REFDATA_UPDATE_SCHEDULE (cron syntax, in the time zone TZ).
set -eu

schedule=${REFDATA_UPDATE_SCHEDULE:-0 1 * * *}
crontab=/tmp/refdata-update.crontab
echo "$schedule /usr/local/bin/refdata-run" > "$crontab"
supercronic -test "$crontab"
echo "refdata-update: scheduled at '$schedule' (TZ ${TZ:-UTC})"

# In the background, so that its retries do not hold back the schedule and supercronic gets SIGTERM as PID 1.
# The lock in refdata-update keeps a scheduled run from overlapping it; supercronic reaps it when it ends.
/usr/local/bin/refdata-run &

exec supercronic -passthrough-logs "$crontab"
