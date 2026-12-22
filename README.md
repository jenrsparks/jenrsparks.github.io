# Jen Sparks //

This is my own version of a digital garden, forked from the [digital-garden-jekyll-template](https://github.com/maximevaillancourt/digital-garden-jekyll-template). Really, it's more a projects and landing space, but I enjoy some of the quality of life factors found within the digital garden paradigm, so it was a good a starting point as any.

**Original tutorial:** [Setting up your own digital garden with Jekyll](https://maximevaillancourt.com/blog/setting-up-your-own-digital-garden-with-jekyll)

## Features

- Original:
  - Based on Jekyll, a static website generator
  - Supports Roam-style double bracket link syntax to other notes
  - Creates backlinks to other notes automatically
  - Includes graph visualization of the notes and their links
  - Features a simple and responsive design
  - Supports Markdown or HTML notes
- New & Improved:
  - Graph visualization can be filtered to specific categories with color-coding for `placeholder` pages (grayed out)
  - Improved colors
  - Lightbox support has been added
  - GitHub Actions use Node.js 24-compatible releases

## Local development

Open the repository in its devcontainer. It installs the Ruby and Node versions used by CI, then runs `bundle install` and `npm ci`.

Note URLs use their folder and slug (for example, `/writing/dual-theme`). Add a
matching permalink default in `_config.yml` when introducing a new notes folder.
Restart Jekyll after changing `_config.yml`.

To run the build locally:

```sh
bundle exec jekyll serve --host 0.0.0.0 --port 4000
```

To validate enumerated front matter values and text-to-icon pairs:

```sh
npm test
```

To validate the production Jekyll build locally:

```sh
JEKYLL_ENV=production bundle exec jekyll build --baseurl ""
```

GitHub Actions supplies the Pages base path during deployment; the local command uses an empty base URL.

## License

Source code is available under the [MIT license](LICENSE.md). Please respect it.
