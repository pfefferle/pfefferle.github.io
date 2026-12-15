# pfefferle.dev

This is the source of my personal website, [pfefferle.dev](https://pfefferle.dev/).

It is a small Jekyll site on GitHub Pages, based on the [github/personal-website](https://github.com/github/personal-website) template. Most of the content comes from GitHub itself: name, bio, avatar and repositories are loaded at build time through [jekyll-github-metadata](https://github.com/jekyll/github-metadata).

## What is on the page

- **My Projects**: my own repositories (no forks), sorted by stars. Configured under `projects` in `_config.yml`.
- **Automattic & IndieWeb**: projects I work on in the [Automattic](https://github.com/Automattic) and [IndieWeb](https://github.com/indieweb) organizations, sorted by the number of my pull requests. GitHub Pages only knows my own repositories, so `bin/org-projects.sh` writes this list to `_data/org_projects.json`. A [weekly workflow](.github/workflows/org-projects.yml) runs the script and commits the result. A repository is listed when I recently contributed to it and have at least 5 pull requests and 10% of all its pull requests (`MIN_PRS` and `MIN_SHARE`).
- **On pfefferle.dev** (sidebar): every repository of mine with GitHub Pages enabled, except archived ones. They are served under `pfefferle.dev/<repo>/` because of the `CNAME` of this repository. Repositories with their own domain are listed under `subpages.exclude` in `_config.yml`.
- **Social links**: Bluesky, GitHub, Mastodon, WordPress.org and notiz.blog, configured under `social_media` in `_config.yml`. The icons are in `_data/social_media.yml`. All links have `rel="me"`, so Mastodon can verify them.
- **Interests**: `topics` in `_config.yml`.

Blog posts go to `_posts/`, but I write on [notiz.blog](https://notiz.blog), so the section is hidden as long as there are no posts.

## Run it locally

You need Ruby and Bundler.

```
bundle install
bundle exec jekyll serve
```

Then open http://localhost:4000.

To update the Automattic & IndieWeb list by hand:

```
bash bin/org-projects.sh
```

Without a GitHub token some metadata might be missing. Set `JEKYLL_GITHUB_TOKEN` to a personal access token to get the full data, see the [jekyll-github-metadata docs](https://github.com/jekyll/github-metadata/blob/main/docs/authentication.md).

## Deploy

Every push to `master` is built and published by GitHub Pages.

## License

MIT, see [LICENSE.txt](LICENSE.txt).
