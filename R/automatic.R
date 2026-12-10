# This provides functions for automatic translations with online APIs

#' @noRd
skill_dir_options <- function() {
  c(
    claude = ".claude/skills",
    agents = ".agents/skills"
  )
}

#' @noRd
detect_skill_dirs <- function() {
  skill_dirs <- skill_dir_options()

  skill_dirs[
    dir.exists(file.path(getwd(), dirname(skill_dirs)))
  ]
}

#' @noRd
ask <- function(question) {
  !interactive() || menu(c("Yes", "No"), title = question) == 1
}

#' @noRd
is_inside_project <- function(path) {
  is_absolute <- grepl("^([/\\\\~]|[A-Za-z]:)", path)
  goes_up <- ".." %in% strsplit(path, "[/\\\\]")[[1]]

  !is_absolute && !goes_up
}

#' @noRd
custom_skill_dir <- function() {
  path <- trimws(readline("Path to the skills directory, relative to the project: "))

  if (!nzchar(path)) {
    return(NULL)
  }

  if (!is_inside_project(path)) {
    message("The path must be relative and stay inside the project, so agents can find the skill.")
    return(NULL)
  }

  if (!dir.exists(path) && !ask(paste0(path, " does not exist. Create it?"))) {
    return(NULL)
  }

  path
}

#' @noRd
prompt_skill_dirs <- function() {
  skill_dirs <- skill_dir_options()

  choice <- menu(
    choices = c(
      "Claude Code (.claude/skills)",
      "Copilot / Codex (.agents/skills)",
      "Both",
      "Custom path"
    ),
    title = "Where should the shiny-i18n skill be installed?"
  )

  if (choice == 0) {
    return(NULL)
  }

  switch(
    choice,
    skill_dirs["claude"],
    skill_dirs["agents"],
    skill_dirs,
    custom_skill_dir()
  )
}

#' @noRd
install_skill_files <- function(skill_dirs) {
  skill_template <- system.file(
    "templates",
    "skills",
    "shiny-i18n",
    "SKILL.md",
    package = "shiny.i18n"
  )

  invisible(lapply(skill_dirs, function(skill_dir) {
    dest_dir <- file.path(skill_dir, "shiny-i18n")

    dest <- file.path(dest_dir, "SKILL.md")

    dir.create(
      dest_dir,
      recursive = TRUE,
      showWarnings = FALSE
    )

    if (file.exists(dest)) {
      if (!ask(paste0("A shiny-i18n skill already exists in ", skill_dir, ". Overwrite it?"))) {
        message("Kept the existing shiny-i18n skill in ", skill_dir)
        return(NULL)
      }
    }

    if (!file.copy(skill_template, dest, overwrite = TRUE)) {
      stop("Could not write ", dest, call. = FALSE)
    }

    message("shiny-i18n skill added to: ", skill_dir)
  }))
}

#' @noRd
update_agents_md <- function() {
  dest <- file.path(getwd(), "AGENTS.md")
  pointer <- readLines(
    system.file(
      "templates",
      "agents_md",
      "AGENTS.md",
      package = "shiny.i18n"
    )
  )

  if (!file.exists(dest)) {
    writeLines(c("# AGENTS.md", "", pointer), dest)
  } else if (
    !any(grepl("`shiny-i18n` skill", readLines(dest, warn = FALSE), fixed = TRUE))
  ) {
    write(
      c("", pointer),
      file = dest,
      append = TRUE
    )
  }

  invisible(NULL)
}

#' Add a shiny.i18n skill for AI coding agents to a project.
#' This installs a \code{shiny-i18n} skill file with \code{shiny.i18n}
#' guidance for AI coding agents (translation file formats, adding
#' languages/strings, loading translations) into the current project, and
#' adds a short pointer to it in \code{AGENTS.md}.
#' @export
#' @examples
#' \dontrun{
#'   use_i18n_skill()
#' }
use_i18n_skill <- function() {
  detected <- detect_skill_dirs()

  message("Agent folders found: ", if (length(detected)) toString(dirname(detected)) else "none")

  if (interactive() || length(detected) == 0) {
    detected <- prompt_skill_dirs()

    if (is.null(detected)) {
      message("Cancelled. No skill was installed.")
      return(invisible(NULL))
    }
  }

  install_skill_files(detected)

  if (ask("Create or append AGENTS.md with a pointer to the shiny-i18n skill?")) {
    update_agents_md()
    message("AGENTS.md now points to the shiny-i18n skill.")
  }

  invisible(NULL)
}

#' Translate with Google cloud
#'
#' This is wrapper for \code{gl_translate} function from \code{googleLanguageR}
#' package.
#'
#' @param txt_to_translate character with text to translate
#' @param target_lang character with language code
#' @export
translate_with_google_cloud <- function(
  txt_to_translate,
  target_lang
) {
  tr <- tryCatch({
    googleLanguageR::gl_translate(
      txt_to_translate,
      target = target_lang
    )$translatedText
  },
  error = function(cond) {
    message("!!!")
    message(cond$message)
    message("Did you set you google cloud API credentials correctly?")
    message("Check how here: https://github.com/ropensci/googleLanguageR/")
    txt_to_translate
  })
  tr
}
