#!/bin/sh
# Brings the server copy up to date with GitHub and restarts the Node.js app,
# but only when GitHub has something new. Meant for a cPanel cron job, e.g.
# every 15 minutes (the shortest register.lk allows):
#   /bin/sh /home/regalhwl/nusky-app/deploy/update-from-github.sh
# It prints nothing when there is nothing to do, so cron only emails you when
# it updated the site or could not.
PATH=/usr/local/cpanel/3rdparty/bin:/usr/local/bin:/usr/bin:/bin:$PATH
cd "$(dirname "$0")/.." || exit 1

git fetch --quiet origin main || { echo "Could not reach GitHub."; exit 1; }
[ "$(git rev-parse HEAD)" = "$(git rev-parse origin/main)" ] && exit 0

if ! git merge --ff-only --quiet origin/main; then
  echo "Could not update. Files changed on the server that git does not expect:"
  git status --short
  exit 1
fi
mkdir -p tmp && touch tmp/restart.txt
echo "Updated to $(git log -1 --format='%h %s') and restarted the app."
