#!/usr/bin/env Rscript

# input arguments order
args <- commandArgs(trailingOnly = TRUE)
rds_path <- args[1]
conf_file <- args[2]

# get cranrepo and maintainer information
source(conf_file)

# set cran repo
options(repos = c(CRAN = cranrepo.url))

cat("... SYNC > CRAN and Bioconductor", "\n")

# check for old
#old <- as.data.frame(suppressMessages(old.packages(repos = BiocManager::repositories())))
#old <- as.data.frame(suppressMessages(old.packages(repos = BiocManager::repositories(version = bioc.version))))
old <- as.data.frame(suppressMessages(old.packages(lib.loc = .Library, repos = BiocManager::repositories(version = bioc.version))))
saveRDS(old, paste0(rds_path, "old.rds"))

# download all available
#pkgsdb <- suppressMessages(available.packages(repos = BiocManager::repositories()))
#pkgsdb <- suppressMessages(available.packages(repos = BiocManager::repositories(version = bioc.version)))
pkgsdb <- suppressMessages(available.packages(repos = BiocManager::repositories(version = bioc.version), fields = "SystemRequirements"))

# fill in SystemRequirements, which the package indexes do not contain
# CRAN: from CRAN's package database
cran <- tools::CRAN_package_db()
for (i in 1:nrow(cran)) {
  p <- cran$Package[i]
  if (is.element(p, rownames(pkgsdb))) {
    pkgsdb[p, "SystemRequirements"] <- cran$SystemRequirements[i]
  }
}

# Bioconductor: from each repository's VIEWS file
bioc.repos <- c("bioc", "data/annotation", "data/experiment", "workflows")
for (r in bioc.repos) {
  views <- read.dcf(url(paste0(bioc.url, bioc.version, "/", r, "/VIEWS")))
  if (is.element("SystemRequirements", colnames(views))) {
    for (i in 1:nrow(views)) {
      p <- views[i, "Package"]
      if (is.element(p, rownames(pkgsdb))) {
        pkgsdb[p, "SystemRequirements"] <- views[i, "SystemRequirements"]
      }
    }
  }
}

saveRDS(pkgsdb, paste0(rds_path, "pkgsdb.rds"))

cat("... DONE > Saved to", rds_path, "\n")
