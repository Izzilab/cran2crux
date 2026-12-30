# cran2crux: write CRUX ports for R-packages
[![Badge](https://img.shields.io/badge/Origin-Slackalaxy-green)](https://github.com/slackalaxy/cran2crux)
[![Badge](https://img.shields.io/badge/Preprint-bioRxiv-red)](https://www.biorxiv.org/content/10.64898/2026.05.09.723963)
[![CRAN](https://img.shields.io/badge/CRAN-blue?logo=r&logoColor=white)](https://cran.r-project.org/)
[![Bioconductor](https://img.shields.io/badge/Bioconductor-9B5DE5?logo=bioconductor&logoColor=white)](https://bioconductor.org/)
[![CRUX](https://img.shields.io/badge/Linux-CRUX-orange)](https://crux.nu/)
[![r4 Ports](https://img.shields.io/badge/Ports-r4-orange)](https://crux.nu/portdb/?a=repo&q=r4)

## Description
`cran2crux` automatically generates [CRUX](https://crux.nu/) port(s) for [R](https://www.r-project.org/)-packages available from [CRAN](https://cran.r-project.org/) and [Bioconductor](https://bioconductor.org/). It also supports recursive dependency resolution and potential updates check. The main repository is [slackalaxy/cran2crux](https://github.com/slackalaxy/cran2crux), while [Izzilab/cran2crux](https://github.com/Izzilab/cran2crux) is a fork kept in sync with it.

## Requirements
* BASH
* R
* BiocManager
* BiocVersion

## Usage at-a-glance
```sh
# Single R-package
cran2crux Seurat

# R-package + dependencies (recursive)
cran2crux Seurat -r

# R-package + dependencies + optional dependencies (recursive)
cran2crux Seurat -ro

# Check for updates
cran2crux -so

# Generate updated ports for outdated R-packages
cran2crux -u
```

## Run without installing
```r
# In R, install BiocManager and BiocVersion for the release set in cran2crux.conf:
install.packages("BiocManager")
BiocManager::install(version = "3.24")
```
Quick example:
```sh
# Get cran2crux and navigate to an empty directory
git clone https://github.com/izzilab/cran2crux
cd cran2crux
mkdir rports
cd rports

# Generate a port for Seurat and dependencies
bash ../cran2crux Seurat -r
```
## r4: ports repository for R packages
**r4** is our ports repository for R-packages, maintained by `cran2crux` and can be found [at GitHub](https://github.com/slackalaxy/crux-ports/tree/main/r4) or CRUX's [portdb](https://crux.nu/portdb/?a=search&q=r4). Grab the CRUX specific HttpUp and public key files: [r4.httpup](https://raw.githubusercontent.com/slackalaxy/crux-ports/main/r4/r4.httpup), [r4.pub](https://raw.githubusercontent.com/slackalaxy/crux-ports/main/r4/r4.pub) and place them in `/etc/ports`.

## Installation on CRUX
R is available in *contrib*, so make sure you have the repository enabled ([Point 5.7.2 in the Handbook](https://crux.nu/Main/Handbook3-8#ntoc44)). Ports for [r4-biocmanager](https://github.com/slackalaxy/crux-ports/tree/main/r4/r4-biocmanager), [r4-biocversion](https://github.com/slackalaxy/crux-ports/tree/main/r4/r4-biocversion) and [cran2crux](https://github.com/slackalaxy/crux-ports/tree/main/r4/cran2crux) itself are available in the [r4](https://crux.nu/portdb/?a=search&q=r4) repository:
```sh
# if you have the r4 repos enabled:
prt-get depinst cran2crux

# otherwise:
prt-get depinst r

httpup sync https://raw.githubusercontent.com/slackalaxy/crux-ports/main/r4/#r4-biocmanager r4-biocmanager
cd r4-biocmanager
pkgmk -i

httpup sync https://raw.githubusercontent.com/slackalaxy/crux-ports/main/r4/#r4-biocversion r4-biocversion
cd r4-biocversion
pkgmk -i

httpup sync https://raw.githubusercontent.com/slackalaxy/crux-ports/main/r4/#cran2crux cran2crux
cd cran2crux
pkgmk -i
```

## Configuration
Once installed, modify `/etc/cran2crux.conf` to set your maintainer information and the Bioconductor version, which all ports are generated from. Also, you may specify a different [CRAN mirror](https://cran.r-project.org/mirrors.html) (if desired). The file uses R syntax:
```r
maintainer.info <- c("Firstname Lastname, firstname.lastname at email dot com")
cranrepo.url <- "https://cloud.r-project.org"
bioc.version <- "3.24"
```
The installed BiocVersion (port `r4-biocversion`) must match `bioc.version`. When a new R release is out but the matching Bioconductor release is not officially ready yet, update `r4-biocversion` manually for the upcoming release, too.

## Generated Ports
**Naming and version handling**  
Ports are automatically named with an `r4-` prefix, all letters in lowercase, and dots replaced by dashes. Dashes in the upstream version are replaced by dots. Examples:
- R-package: `SeuratObject` → Port: `r4-seuratobject`
- Version: `1.2-3` → Port: `1.2.3`

**Inserting dependencies information**  
Metadata from CRAN/Bioconductor is added, as follows:

* `# Depends on:` `r` followed by packages listed in *Depends*, *Imports*, and *LinkingTo*.
* `# Optional:` packages listed in *Suggests*.

Built-in R packages (e.g. `methods`, `utils`) are omitted. System-level dependencies from the *SystemRequirements* field are matched against `sysreqs_rules.tsv` (based on [r-system-requirements](https://github.com/rstudio/r-system-requirements) and manually curated) and the corresponding CRUX ports are added to `# Depends on:`. The original *SystemRequirements* text is also saved as a `README` for the port.

In the rare case when required dependencies cannot be found on CRAN or Bioconductor (e.g. removed or archived packages), they are still added to `# Depends on:`, so that `prt-get` reports them at installation and it is up to the maintainer to decide how to proceed.

## Example
The tool creates its output in the current working directory, which **must be empty**:
```sh
mkdir rports
cd rports
```

Let's create a port for the [Seurat](https://cran.r-project.org/web/packages/Seurat/) R-package that provides a set of tools for single cell genomics ([Satija lab](https://satijalab.org/seurat/)). The following will create a single port, called `r4-seurat`:

```sh
cran2crux Seurat
```

This is the generated port:
```sh
# Description: R-package Seurat
# URL: https://cran.r-project.org/web/packages/Seurat
# Maintainer: Firstname Lastname, firstname.lastname at email dot com
# Depends on: r make r4-cluster r4-cowplot r4-fastdummies r4-future r4-future-apply r4-generics r4-ggplot2 r4-ggrepel r4-ggridges r4-httr r4-ica r4-igraph r4-irlba r4-jsonlite r4-kernsmooth r4-lifecycle r4-mass r4-matrix r4-matrixstats r4-parallelly r4-patchwork r4-pbapply r4-pls r4-png r4-progressr r4-rann r4-rcolorbrewer r4-rcpp r4-rcppannoy r4-rcppeigen r4-rcpphnsw r4-rcppprogress r4-rcppthread r4-rlang r4-rspectra r4-rtsne r4-scales r4-scattermore r4-sctransform r4-seuratobject r4-uwot
# Optional: r4-ape r4-arrow r4-base64enc r4-biobase r4-blosc r4-circlize r4-complexheatmap r4-data-table r4-delayedarray r4-deseq2 r4-destiny r4-enrichr r4-fitdistrplus r4-genomicranges r4-ggrastr r4-glmgampoi r4-harmony r4-hdf5r r4-iranges r4-leidenbase r4-limma r4-lmtest r4-mast r4-metap r4-miniui r4-mixtools r4-monocle r4-plotly r4-presto r4-r-utils r4-rbioformats r4-reticulate r4-rfast2 r4-rocr r4-rsvd r4-s4vectors r4-sf r4-shiny r4-singlecellexperiment r4-sp r4-spatstat-explore r4-spatstat-geom r4-spls r4-summarizedexperiment r4-testthat r4-vgam

name=r4-seurat
version=6.0.1
release=1
source=(https://cloud.r-project.org/src/contrib/Seurat_${version}.tar.gz)

build() {
	cd Seurat
	mkdir -p $PKG/usr/lib/R/library
	R CMD INSTALL . -l $PKG/usr/lib/R/library
}
```
Although the dependencies rows are automatically filled, the corresponding ports are *not* created. Adding the `-r` (`--recursive`) option will create ports for `Seurat` and what it depends on, recursively (make sure working directory is **empty**):
```sh
cran2crux Seurat -r
```
Processing Seurat and its dependencies recursively yields a total of 84 ports in about 49 seconds on an Intel Xeon X5670 @2.93GHz, including synchronization with CRAN and Bioconductor, or about 4 seconds with the data synced beforehand, as reported by `time` (see Table 1, Benchmarks). Passing `-ro` (`--recursive-opt`) will do as above, including what's optional (WARNING: this is quite time-consuming):
```sh
cran2crux Seurat -ro
```
To check which of the installed ports have a newer version upstream, pass the `-so` (`--show-old`) option:
```sh
cran2crux -so
```
The output reports the port, R-package name, versions differences, as well as the repository:
```
          Port  R_package Installed ReposVer Repository
 r4-assorthead assorthead     1.6.0    1.6.1       BioC
      r4-cpp11      cpp11     0.5.4    0.5.5       CRAN
 r4-data-table data.table  1.18.2.1   1.18.4       CRAN
      r4-limma      limma    3.68.0   3.68.2       BioC
   r4-nanonext   nanonext     1.8.2    1.9.0       CRAN
```
This will create updated ports for the five R-packages above, by simply passing `-u` (`--update`):
```sh
cran2crux -u
```
## Benchmarks
|condition|time (s)|run 1|run 2|run 3|mean|stdev
-|-|-|-|-|-|-
default|real|50.014|48.211|47.493|48.573|1.299
default|user|43.251|41.761|41.040|42.017|1.128
default|sys|5.590|5.475|5.459|5.508|0.071
|||||
no download|real|4.298|4.348|4.365|4.337|0.035
no download|user|3.771|3.812|3.839|3.807|0.034
no download|sys|0.531|0.539|0.530|0.533|0.005

>**Table 1. Performance of cran2crux**. Generating ports for Seurat and its dependencies (-r) was timed in 3 independent runs, 
on an Intel(R) Xeon(R) CPU X5670 @ 2.93GHz, under the following conditions: default (sync with upstream, including SystemRequirements, followed by recursive dependency resolution) and no download (upstream pre-synced, recursive dependency resolution only). Time of each run (1-3) is given in seconds: real (total elapsed time), user (time in user-space code) and sys (time in kernel/system calls). Mean and stdev values were calculated in R.

## Known issues

Generated ports build without changes in most cases. Known exceptions, found when rebuilding the r4 repository on a clean CRUX 3.8 system:

* **Optional system requirements.** The SystemRequirements field is free text and often lists optional tools (e.g. LaTeX for vignettes, or alternatives such as ImageMagick or FFmpeg). All matches go into `# Depends on:`, so check the README of the port and remove what is not needed (e.g. r4-mlr, r4-animation, r4-rgl, r4-nloptr).
* **Requirements not in the catalog.** Names without a rule in `sysreqs_rules.tsv` are not mapped (e.g. ffmpeg). They are still listed in the README of the port.
* **R built without Tcl/Tk.** Packages using R's `tcltk` (e.g. r4-misc3d) fail if R itself was built without `tk`. Install `tk` and rebuild `r` first.
* **Incompatibilities with system libraries.** Some packages need a patch against newer system libraries until fixed upstream (e.g. r4-gert with libgit2 2.0).
* **Bundled binaries.** Some packages download libraries at build time (e.g. r4-torch); their ports need manual changes.
* **Dependencies missing upstream.** A few Bioconductor packages may (temporarily) depend on packages no longer on CRAN or Bioconductor (e.g. ChAMP needing RPMM). These are listed in `# Depends on:` and must be ported manually.

## Maintenance
`cran2crux` and the **r4** repository are maintained by Petar Petrov at the University of Oulu.

* **Supported versions:** the current R release in CRUX and the matching Bioconductor release, set in `cran2crux.conf`. Older releases are not supported.
* **Updates:** the r4 ports are regenerated with `cran2crux -u` as new versions appear on CRAN and Bioconductor, and fully rebuilt with each new Bioconductor release.
* **Broken ports:** report them at [slackalaxy/crux-ports](https://github.com/slackalaxy/crux-ports/issues). They are fixed (e.g. with a patch) or, if this is not possible, removed from r4 until fixed upstream.
* **Problems with cran2crux itself:** report them at [slackalaxy/cran2crux](https://github.com/slackalaxy/cran2crux/issues).

## Links
* [R project](https://www.r-project.org/)
* [The Comprehensive R Archive Network](https://cran.r-project.org/)
* [CRAN Mirrors](https://cran.r-project.org/mirrors.html)
* [Bioconductor](https://bioconductor.org/)
* [CRUX](https://crux.nu/)
* [R package Guidelines at Arch Linux wiki](https://wiki.archlinux.org/title/R_package_guidelines)

![img](./cran2crux.png)
