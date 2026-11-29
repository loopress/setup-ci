A minimal Loopress project, deployed by the `deploy-action` job of `.github/workflows/ci.yml` to the WordPress the main action boots on the runner. It checks that `deploy/action.yml` runs end to end: CLI install, config restore, drift guard (skipped, the site is fresh), `lps push`, `lps diff`.

It pins one small WordPress.org plugin the `wordpress` image does not ship (Hello Dolly and Akismet are preinstalled, Loopress refuses to take them over).

The verify step (`lps diff`) fails today: it reports what the site has for resources this project doesn't use (`composer.json`, `composer.lock`, menu locations) as drift. CLI bug tracked in the Loopress backlog, "Diff Reports Resources the Project Doesn't Use". Don't commit the site's files here to hide it: the site's `composer.json` pins the PHP version of the Docker image. Once fixed, drop the plugin too, to cover an empty project.
