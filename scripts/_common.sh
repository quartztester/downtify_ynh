#!/bin/bash

#=================================================
# COMMON VARIABLES AND CUSTOM HELPERS
#=================================================

# Build the Vue SPA with the app's URL path baked into asset and API URLs.
downtify_build_frontend() {
    local base_url=""
    if [ "$path" != "/" ]; then
        base_url="$path"
    fi

    ynh_exec_as_app env HOME="$install_dir" PATH="$path_with_nodejs" \
        DOWNTIFY_BASE_URL="$base_url" \
        bash -c "cd '$install_dir/frontend' && npm ci --no-audit --no-fund && npm run build" 2>&1
    rm -rf "$install_dir/frontend/node_modules"
}

# Recreate the pip venv; requirements change between releases.
downtify_build_venv() {
    rm -rf "$install_dir/venv"
    ynh_exec_as_app env HOME="$data_dir" \
        python3 -m venv "$install_dir/venv"
    ynh_exec_as_app env HOME="$data_dir" \
        bash -c "cd '$install_dir' && '$install_dir/venv/bin/pip' install --quiet --no-input --disable-pip-version-check -r requirements.txt"
}
