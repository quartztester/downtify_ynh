A fresh install has one account: `admin` / `downtify`. Change the password in Settings → General right away. Downtify has its own accounts and OpenID Connect support; the YunoHost portal does not log you into the app.

YouTube may sign out server IPs ("Sign in to confirm you're not a bot"). Upload a `cookies.txt` in Settings → YouTube cookies, then raise *Pause between downloads* if YouTube still rate-limits.

The music folder `$data_dir/downloads` can be shared with Jellyfin/Navidrome/Plex by pointing them at that path.

To use PostgreSQL instead of SQLite, set the `DATABASE_URL` variables in the app's environment file `/var/www/$app/.env` and restart the service — the file is re-rendered on every app upgrade, so keep your change noted.
