# zonedstorage.io

This website is built using [Docusaurus 3](https://docusaurus.io/), a modern
static website generator.

## Prerequisites

For local builds, use Node.js 24 and Yarn Classic (1.x), as on GitHub Actions.

On Fedora/CentOS systems, run:

```
$ sudo dnf install nodejs yarnpkg
```

On Debian/Ubuntu systems, run:

```
$ sudo apt-get install nodejs npm
$ npm install --global yarn
```

On macOS systems install [Homebrew](https://brew.sh/) and run:

```
$ brew install node
$ npm install --global yarn
```

## Building the site

To build the zonedstorage.io site, run:

```
$ make
```

To test changes locally before deploying, the following command can be used.

```
$ make serve
```

A local http server is run to locally serve the site on http://0.0.0.0:3000.

`yarn build` (used by `make`) writes its generated files to
`.docusaurus-build`, while the `yarn start` development server uses
`.docusaurus`. This lets a production build run while the development server is
running: sharing one directory makes the server load production-only client
modules such as the Google Analytics page-view tracker, which then fails with
`window.gtag is not a function`. `yarn clear` removes both directories.

### Site theme and landing page

The front page is implemented in `src/pages/index.js`, with scoped styles in
`src/css/index.module.css`. Its interactive sequential-write model has three
selectable zones of eight contiguous blocks, each labeled with its LBA range (one
LBA per block) and showing its write pointer. Finish Zone transitions the selected
zone to Full without writing its remaining blocks, which are shown hatched.
Filling or finishing a zone selects the next one with space; when all three
are full, `src/components/Fireworks.js` plays a one-time cartoon fireworks show
on a full-viewport canvas: outlined rockets with smoke trails, comic burst words,
shaped bursts, and a finale with confetti. The canvas ignores pointer input and
removes itself when the show ends; it is skipped when reduced motion is
requested. The page also provides guided documentation links and a copyable
Linux emulation example.
Navigation, search, theme switching, and code blocks use Docusaurus components.
The shared `--landing-*` palette, documentation styles, navbar, and footer are
defined in `src/css/custom.css`. The Getting Started overview uses
`src/css/getting-started.module.css`; its routes and content are in
`src/pages/docs/getting-started/index.js`. Footer links and legal text remain
configured in `docusaurus.config.js`. Keep page copy factual: describe
interfaces, constraints, and documented components.

The navbar logo and favicon are generated from `static/img/zs-logo.svg`:

```sh
rsvg-convert --width 200 --height 200 --output static/img/zs-logo.png static/img/zs-logo.svg
for s in 16 32 48 64; do rsvg-convert --width $s --height $s --output /tmp/zs-logo-$s.png static/img/zs-logo.svg; done
magick /tmp/zs-logo-16.png /tmp/zs-logo-32.png /tmp/zs-logo-48.png /tmp/zs-logo-64.png static/img/zs-logo.ico
```

Render each icon size with `rsvg-convert`, which keeps the corners
transparent. Passing the SVG directly to `magick` rasterizes it on a white
background.

For a live preview, run `yarn start --host 0.0.0.0 --no-open`. Check desktop and
mobile layouts in both light and dark mode. In the zone model, finish a zone to
verify auto-selection of the next zone with space, then fill all three, reset
and refill one to replay the animation, including keyboard operation and
reduced-motion mode. Check documentation links and code copying. Check the
navbar, footer, article, sidebar, TOC, tables, and Getting Started overview in
both themes. Run `yarn build` to check production rendering and links.

## Deploying

GitHub Actions runs `make build` on pull requests to `main` without publishing.
Every push to `main` (including a merged pull request) builds the site and
deploys the resulting `build/` directory directly to GitHub Pages. A failed
build leaves the published site unchanged.

To redeploy, open **Actions → Build and deploy zonedstorage.io → Run workflow**
and select `main`. Other branches build without deploying.

For initial setup, choose **Settings → Pages → Build and deployment → Source →
GitHub Actions**. Verify that the custom domain is `zonedstorage.io` and
**Enforce HTTPS** is enabled. The workflow does not push to `gh-pages`.

## Package Dependencies Management

`make all` installs the versions recorded in `yarn.lock`. Commit changes to
`yarn.lock` alongside any dependency changes in `package.json`.
Yarn warns about the security fixes in `resolutions` because the upstream
packages still request older versions. When upgrading Docusaurus or Cheerio,
remove overrides that are no longer needed and check both `make build` and
`yarn start`.

To install dependencies without building the site, run:

```
$ make dependencies
```

To upgrade all package dependencies to their latest version, run:

```
$ make upgrade
```

## Contributing

Feel free to submit a pull request to contribute changes and improvements. 

We follow the Contributor Covenant Code of Conduct as outline [here](CODE_OF_CONDUCT.md).

## Copying and License

The site source code is released as open source software under the GPL v3 license, see [COPYING](COPYING) and the [LICENSE](LICENSE) files in the project root for the full copying and license texts.