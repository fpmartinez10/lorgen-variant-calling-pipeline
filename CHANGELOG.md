# Changelog

## 1.1.0

### Added
- `k8s` profile: runs each task as a pod through Nextflow's Kubernetes executor (`conf/k8s.config`).
- `k8s/` manifests and `k8s/run-kind.sh` to run the pipeline on a local kind cluster.
- GitHub Actions workflow that runs the pipeline on a kind cluster for every pull request.
- `bin/fetch_test_data.sh` to download a small public test data set.

### Fixed
- The workflow now parses on current Nextflow (reserved `_` identifier).
- `FASTQC` is called twice through aliases, as DSL2 requires.
- The `test` profile now runs on the downloaded test data.
- `BWA_INDEX` no longer assumes the reference is named `genome.fa`.

## 1.0.0

Initial public release.
