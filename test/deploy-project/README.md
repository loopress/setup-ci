A minimal Loopress project, deployed by the `deploy-action` job of `.github/workflows/ci.yml` to the WordPress the main action boots on the runner. It checks that `deploy/action.yml` runs end to end: CLI install, config restore, `lps push`, `lps diff`.

It holds one option and nothing else, so it also covers a project that leaves most resources unused: `lps diff` must not report the site's own Composer files or menu locations as drift (fixed in `@loopress/cli` 0.38.0). Don't commit the site's files here: the site's `composer.json` pins the PHP version of the Docker image.
