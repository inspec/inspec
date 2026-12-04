#!/usr/bin/env bash

set -eo pipefail

export PLAN='inspec'
export CHEF_LICENSE="accept-no-persist"
export HAB_LICENSE="accept-no-persist"

echo "--- checking if git is installed"
if ! command -v git &> /dev/null; then
    echo "Git is not installed. Installing Git..."
    sudo yum install -y git
else
    echo "Git is already installed."
    git --version
fi

echo "--- add an exception for this directory since detected dubious ownership in repository at /workdir"
git config --global --add safe.directory /workdir

echo "--- git status for this workdir"
git status

echo "--- host ruby version"
ruby -v

export project_root="$(git rev-parse --show-toplevel)"
echo "The value for project_root is: $project_root"

export HAB_NONINTERACTIVE=true
export HAB_NOCOLORING=true
export HAB_STUDIO_SECRET_HAB_NONINTERACTIVE=true
export HAB_BLDR_CHANNEL="base-20261130"
export HAB_REFRESH_CHANNEL="base-20261130"
export HAB_FALLBACK_CHANNEL="base-2025"

echo "--- system details"
uname -a

echo "--- Installing Habitat"
id -a
curl https://raw.githubusercontent.com/habitat-sh/habitat/main/components/hab/install.sh | bash

# Set HAB_ORIGIN after Habitat installation
echo "--- Setting HAB_ORIGIN to 'ci' after installation"
export HAB_ORIGIN='ci'

echo "--- Generating fake origin key"
hab origin key generate $HAB_ORIGIN
# Use a glob loop instead of `realpath` (GNU-only, unavailable on macOS).
# Check /hab/cache/keys (Linux) first, then $HOME/.hab/cache/keys (macOS).
HAB_CI_KEY=""
for f in /hab/cache/keys/"$HAB_ORIGIN"*.pub "$HOME/.hab/cache/keys/$HAB_ORIGIN"*.pub; do
    if [ -f "$f" ]; then
        HAB_CI_KEY="$f"
        break
    fi
done
export HAB_CI_KEY
if [ -f "$HAB_CI_KEY" ]; then
    hab origin key import < "$HAB_CI_KEY"
else
    echo "Origin key for $HAB_ORIGIN not found in /hab/cache/keys or $HOME/.hab/cache/keys"
    exit 1
fi


echo "--- Building $PLAN"
cd "$project_root"
DO_CHECK=true hab pkg build .

echo "--- Sourcing 'results/last_build.sh'"
if [ -f ./results/last_build.env ]; then
    cat ./results/last_build.env
    . ./results/last_build.env
    export pkg_artifact
fi

echo "+++ Installing ${pkg_ident:?is undefined}"
echo "++++"
echo $project_root
echo "+++"
# Skip -b (binlink into /usr/local/bin) — requires root on macOS; PATH is set below via hab pkg path.
hab pkg install "${project_root:?is undefined}/results/${pkg_artifact:?is undefined}"

echo "--- Removing world readability from /usr/local/bundle"
# /usr/local/bundle only exists in Docker Ruby images (Linux). Skip on macOS.
[ -d /usr/local/bundle ] && chmod go-w /usr/local/bundle || true

echo "+++ Testing $PLAN"

PATH="$(hab pkg path ci/inspec)/bin:$PATH"
export PATH
echo "PATH is $PATH"

ruby_version="$(hab pkg exec ci/inspec ruby -e 'print RUBY_VERSION')"
if [ "$ruby_version" != "3.4.13" ]; then
    echo "Expected Ruby 3.4.13 from base-20261130, got $ruby_version" >&2
    exit 1
fi
echo "--- Testing with Ruby $ruby_version from the built Habitat package"

pushd "$project_root/test/artifact"
hab pkg exec ci/inspec rake
