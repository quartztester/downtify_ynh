# downtify — packaging design

Downtify is a yt-dlp-backed music/podcast downloader with its own FastAPI backend and Vue SPA. The SPA bakes its base path into built asset and API URLs — that single property forces a frontend rebuild whenever the URL changes.

Anything not mentioned below is standard YunoHost boilerplate identical in most packages.

## Lifecycle
- **Install:** source tarball → `ynh_nodejs_install` + `npm ci && npm run build` (base URL baked) → pip venv → render `.env`/systemd/nginx → start, gated on "Uvicorn running" in the app log.
- **Upgrade:** same two builders re-run (`downtify_build_frontend`, `downtify_build_venv`); `.env` re-rendered; data dir, venv cache and Node install survive untouched.
- **Backup/restore:** install_dir + data_dir + conf archived; venv and node_modules are NOT restored by rebuild — they ride in the archive; nothing is regenerated.

## Decisions
- **Source:** GitHub tag tarball with sha256 pin and `latest_github_tag` autoupdate ([manifest.toml L47-L50](../manifest.toml#L47-L50)).
- **Runtime:** Debian python3 venv + pinned `requirements.txt` ([scripts/_common.sh L23-L29](../scripts/_common.sh#L23-L29)); Node 22 via `ynh_nodejs_install` exists only to build the SPA — `node_modules` deleted right after ([scripts/_common.sh L8-L20](../scripts/_common.sh#L8-L20)).
- **Services:** one unit; app also spawns yt-dlp/ffmpeg subprocesses on demand — no extra units.
- **Storage:** SQLite files in `data_dir` (auth + library DBs) via `DATABASE_DIR`; downloads under `data_dir/downloads` ([conf/app.env L3-L5](../conf/app.env#L3-L5)). No postgres/redis resource.
- **Auth:** `ldap=false sso=false` — app has its own login (default `admin` / downtify default password, forced change documented in POST_INSTALL); YNH SSOw front gate optional via `init_main_permission` (default `visitors`) ([manifest.toml L43-L45](../manifest.toml#L43-L45)).
- **Email:** none.
- **Path:** subdir-capable; SPA base comes from the `DOWNTIFY_BASE_URL` build env (patched vite config), NOT from a runtime setting ([patches/main/0001-spa-base-url.patch L6-L13](../patches/main/0001-spa-base-url.patch#L6-L13)).
- **Ports/firewall:** loopback only (`HOST=127.0.0.1`); port resource keeps it ufw-owned ([conf/app.env L1-L2](../conf/app.env#L1-L2)).
- **Scheduler:** none.
- **Migration:** app's own SQLite migrations run at start; package just swaps code.
- **Sandboxing:** example_ynh hardening block verbatim ([conf/systemd.service L12-L28](../conf/systemd.service#L12-L28)).
- **Backup:** whole install_dir + data_dir; no sidecar lists (SQLite WAL files vanish between lstat and tar).
- **Admin-surface:** no config panel; app's own Settings page.

## Don't break
- `WEB_GUI_LOCATION` must stay an absolute install-dir path — upstream default `/downtify/frontend/dist` is a Docker-ism and kills startup ([conf/app.env L3](../conf/app.env#L3)).
- `change_url` rebuilds the SPA: the base path is baked into the built bundle, nginx-only moves 404 every asset ([scripts/change_url L28-L34](../scripts/change_url#L28-L34)).
- The pip venv is deleted and rebuilt on upgrade — requirements move between releases; don't "optimize" into `pip install --upgrade` ([scripts/_common.sh L23-L24](../scripts/_common.sh#L23-L24)).
- SPA assets are served by the app itself (`StaticFiles`), so install_dir traversal for www-data is not needed; `ynh_setup_source`'s 750 stays.
