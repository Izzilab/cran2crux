#!/usr/bin/env Rscript
#
# sysreqs_rules.R: standalone script to write sysreqs_rules.tsv fetching from
# upstream (https://github.com/rstudio/r-system-requirements)

work.d <- "~/"
setwd(work.d)

download.file(url = "https://github.com/rstudio/r-system-requirements/archive/refs/heads/main.tar.gz", destfile = "main.tar.gz")
system("tar xvf main.tar.gz")

files <- list.files(path = paste0(work.d, "r-system-requirements-main/rules"), pattern = "\\.json$", full.names = TRUE)

rule <- c()
pattern <- c()
for (f in files) {
  r <- jsonlite::fromJSON(f)
  name <- sub("\\.json$", "", basename(f))
  for (p in r$patterns) {
    rule <- c(rule, name)
    pattern <- c(pattern, p)
  }
}

rules <- data.frame(rule = rule, pattern = pattern)

crux <- data.frame()
for (port in rules$rule) {
  port <- tolower(port)
  matched <- suppressWarnings(system(paste0("prt-get search --regex '^", port, "$'"), intern = TRUE))
  
  if (matched[1] == port) {
    crux.l <- data.frame(crux = matched[1], matching = "exact")
  } else {
    candidate <- suppressWarnings(system(paste0("prt-get search ", port), intern = TRUE))
    
    if (candidate[1] == "No matching packages found") {
      crux.l <- data.frame(crux = tolower(port), matching = "none")
    } else {
      crux.l <- data.frame(crux = paste(candidate, collapse = " "), matching = "candidate")
    }
  }
  crux <- rbind(crux, crux.l)
}

rules <- cbind(rules, crux)

# manual fixes: Candidates: pick the right one
rules$crux[rules$rule == "python"] <- "python3"
rules$crux[rules$rule == "libjpeg"] <- "libjpeg-turbo"
rules$crux[rules$rule == "sdl2"] <- "libsdl2"
rules$crux[rules$rule == "x11"] <- "xorg-libx11"

# Candidates: wrong, back to the lowercase rule name
rules$crux[rules$rule == "bwidget"] <- "bwidget"
rules$crux[rules$rule == "chrome"] <- "chrome"
rules$crux[rules$rule == "dcraw"] <- "dcraw"
rules$crux[rules$rule == "nlopt"] <- "nlopt"
rules$crux[rules$rule == "mysql"] <- "mysql"
rules$crux[rules$rule == "proj"] <- "proj"
rules$crux[rules$rule == "v8"] <- "v8"

# None: possible CRUX names, check each with prt-get search --regex '^name$' before adding
rules$crux[rules$rule == "berkeleydb"] <- "db"
rules$crux[rules$rule == "atk"] <- "at-spi2-core"
rules$crux[rules$rule == "opengl"] <- "libglvnd"
rules$crux[rules$rule == "libcurl"] <- "curl"
rules$crux[rules$rule == "liblzma"] <- "xz"
rules$crux[rules$rule == "libbz2"] <- "bzip2"
rules$crux[rules$rule == "libzstd"] <- "zstd"
rules$crux[rules$rule == "libicu"] <- "icu"
rules$crux[rules$rule == "libmagic"] <- "file"
rules$crux[rules$rule == "librsvg2"] <- "librsvg"
rules$crux[rules$rule == "libjq"] <- "jq"
rules$crux[rules$rule == "libprotobuf"] <- "protobuf"
rules$crux[rules$rule == "libclang"] <- "clang"
rules$crux[rules$rule == "pkg-config"] <- "pkgconf"
rules$crux[rules$rule == "gnumake"] <- "make"
rules$crux[rules$rule == "fftw3"] <- "fftw"
rules$crux[rules$rule == "tcltk"] <- "tk"
rules$crux[rules$rule == "java"] <- "jdk8-bin"

write.table(x = rules, file = "sysreqs_rules.tsv", sep = "\t", quote = FALSE, row.names = FALSE)

