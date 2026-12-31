# Changelog

## [1.3.0](https://github.com/vln-devsecops/terraform-modules/compare/v1.2.4...v1.3.0) (2026-12-31)


### Features

* **http_api_authorizer:** refuse ID tokens by default, expose the algorithm allowlist ([#498](https://github.com/vln-devsecops/terraform-modules/issues/498)) ([c0c1dd1](https://github.com/vln-devsecops/terraform-modules/commit/c0c1dd1d6fb17298be1660bb5a5a95bc943d7c29))
* **lambda:** architecture and reserved concurrency inputs ([#500](https://github.com/vln-devsecops/terraform-modules/issues/500)) ([9d7e43d](https://github.com/vln-devsecops/terraform-modules/commit/9d7e43d51ab88f9c40cbb9aeb55dfacd45fd1a95))

## [1.2.4](https://github.com/vln-devsecops/terraform-modules/compare/v1.2.3...v1.2.4) (2026-10-09)


### Bug Fixes

* **ci:** sync dependabot automerge workflow with guidance template ([#388](https://github.com/vln-devsecops/terraform-modules/issues/388)) ([c4e066f](https://github.com/vln-devsecops/terraform-modules/commit/c4e066f3446c5c025a79d6c531931f749abbceeb))

## [1.2.3](https://github.com/vln-devsecops/terraform-modules/compare/v1.2.2...v1.2.3) (2026-09-21)


### Bug Fixes

* **static_site_edge_function:** unwrap test-function's request/response envelope ([#323](https://github.com/vln-devsecops/terraform-modules/issues/323)) ([1bb07a0](https://github.com/vln-devsecops/terraform-modules/commit/1bb07a0d6f8c833922875ff9d57de666e91bc146))

## [1.2.2](https://github.com/vln-devsecops/terraform-modules/compare/v1.2.1...v1.2.2) (2026-09-16)


### Bug Fixes

* **http_api_authorizer:** decouple KMS policy count from kms_key_arn nullness ([#309](https://github.com/vln-devsecops/terraform-modules/issues/309)) ([437c862](https://github.com/vln-devsecops/terraform-modules/commit/437c86215c8189402e968fe80f8b4569109d3390))

## [1.2.1](https://github.com/vln-devsecops/terraform-modules/compare/v1.2.0...v1.2.1) (2026-09-09)


### Bug Fixes

* Update Trivy ignore comments for S3 bucket and VPC resources ([#265](https://github.com/vln-devsecops/terraform-modules/issues/265)) ([38db213](https://github.com/vln-devsecops/terraform-modules/commit/38db213f408c95664e47a41ce00de7f71f87e767))

## [1.2.0](https://github.com/vln-devsecops/terraform-modules/compare/v1.1.0...v1.2.0) (2026-09-01)


### Features

* **static_site:** add first-class enable_noindex parameter ([#252](https://github.com/vln-devsecops/terraform-modules/issues/252)) ([24867a1](https://github.com/vln-devsecops/terraform-modules/commit/24867a1486a1cc02732bfcfced09d4db708e77f7))


### Bug Fixes

* **static_site:** add pretty_url_exceptions to protect extensionless static files ([#250](https://github.com/vln-devsecops/terraform-modules/issues/250)) ([d786cd9](https://github.com/vln-devsecops/terraform-modules/commit/d786cd988786d30325d0bb52c354f3803acf0ff7))

## [1.1.0](https://github.com/vln-devsecops/terraform-modules/compare/v1.0.0...v1.1.0) (2026-08-24)


### Features

* **http_api:** support a Lambda REQUEST authorizer (CUSTOM routes) ([f1447e5](https://github.com/vln-devsecops/terraform-modules/commit/f1447e52658e894c1aea54c900f735e8261cda94))

## [1.0.0](https://github.com/vln-devsecops/terraform-modules/compare/v0.19.1...v1.0.0) (2026-08-21)


### Features

* **http_api:** support per-route AWS_IAM authorization ([#175](https://github.com/vln-devsecops/terraform-modules/issues/175)) ([4636fb3](https://github.com/vln-devsecops/terraform-modules/commit/4636fb3ee666fb7dc0f0d767c646895a505661cf))


### Bug Fixes

* adopt canonical hardened automerge template from guidance ([#177](https://github.com/vln-devsecops/terraform-modules/issues/177)) ([28dd76a](https://github.com/vln-devsecops/terraform-modules/commit/28dd76ae647f3489f1675a19fa5eb30afc275bc0))
* **ci:** sync ci_dependabot_automerge.yml, merge directly instead of --auto ([#205](https://github.com/vln-devsecops/terraform-modules/issues/205)) ([eb50b75](https://github.com/vln-devsecops/terraform-modules/commit/eb50b7572e866513a41a1b91ad944ea557efba5c))
* **contact_form:** add random per-stack suffix to fixed resource names ([#174](https://github.com/vln-devsecops/terraform-modules/issues/174)) ([d29b0cd](https://github.com/vln-devsecops/terraform-modules/commit/d29b0cdd9181c5e48206359ca55bbfccda340a5b))
* dynamodb: replace deprecated GSI hash_key/range_key with key_schema ([#159](https://github.com/vln-devsecops/terraform-modules/issues/159)) ([b03931d](https://github.com/vln-devsecops/terraform-modules/commit/b03931d0f14f7bd4edb6c46dd1e6c9282e93a617))
* github_oidc README examples reference a tag that predates the module ([#193](https://github.com/vln-devsecops/terraform-modules/issues/193)) ([31d1a28](https://github.com/vln-devsecops/terraform-modules/commit/31d1a2883a67e5c234257829c8fe87cf44b4ab47))
* resync ci_dependabot_automerge.yml with guidance@main ([#191](https://github.com/vln-devsecops/terraform-modules/issues/191)) ([#192](https://github.com/vln-devsecops/terraform-modules/issues/192)) ([4f9a7a3](https://github.com/vln-devsecops/terraform-modules/commit/4f9a7a31023b60c60c758dbc24809d5be7b4dadd))
* **static_site:** create_before_destroy for CloudFront viewer-request function ([#220](https://github.com/vln-devsecops/terraform-modules/issues/220)) ([bc68b95](https://github.com/vln-devsecops/terraform-modules/commit/bc68b95de7c6f9253b52be4d7a953591da8cec4f))


### Documentation

* mention release-please in README; fix Release-As footer ([eb56d55](https://github.com/vln-devsecops/terraform-modules/commit/eb56d55eed7fd3319fabbfb249efe383d3e839b0))
