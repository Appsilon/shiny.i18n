context("automatic")

test_that("translate_with_google_cloud Should error if API is not set", {
  skip_if_not_installed("googleLanguageR")

  with_mocked_bindings(
    gl_translate = function(txt_to_translate, target) {
      message("Mock: gl_translate called")
      stop("forced error")
    },
    .package = "googleLanguageR",
    {
      # Arrange
      txt <- "Hello, how are you?"
      target_lang <- "fr"

      # Act
      result <- evaluate_promise(
        translate_with_google_cloud(txt, target_lang)
      )

    }
  )

  # Assert
  expected_error_messages <- c(
    "Mock: gl_translate called\n",
    "!!!\n",
    "forced error\n",
    "Did you set you google cloud API credentials correctly?\n",
    "Check how here: https://github.com/ropensci/googleLanguageR/\n"
  )
  expect_equal(result$message, expected_error_messages)

})

test_that("automatic_translate stops when no translation language is set", {
  i18n <- Translator$new(automatic = TRUE)

  with_mocked_bindings(
    translate_with_google_cloud = function(txt_to_translate, target_lang) {
      paste(target_lang, txt_to_translate)
    },
    {
      expect_error(i18n$at("Hello"), "Please provide a 'translation_language'")
      i18n$set_translation_language("fr")
      expect_equal(i18n$at("Hello"), "fr Hello")
    }
  )
})

test_that("use_i18n_skill writes the skill to an existing .claude dir and adds AGENTS.md", {

  # Arrange
  withr::local_dir(withr::local_tempdir())
  dir.create(".claude")

  # Act
  use_i18n_skill()

  # Assert
  expect_true(file.exists(".claude/skills/shiny-i18n/SKILL.md"))
  expect_false(dir.exists(".agents"))
  expect_true(any(grepl("shiny-i18n", readLines("AGENTS.md"))))

})

test_that("use_i18n_skill writes to both agent dirs when both are present", {

  # Arrange
  withr::local_dir(withr::local_tempdir())
  dir.create(".claude")
  dir.create(".agents")

  # Act
  use_i18n_skill()

  # Assert
  expect_true(file.exists(".claude/skills/shiny-i18n/SKILL.md"))
  expect_true(file.exists(".agents/skills/shiny-i18n/SKILL.md"))

})

test_that("use_i18n_skill does not duplicate the AGENTS.md pointer on a second run", {

  # Arrange
  withr::local_dir(withr::local_tempdir())
  dir.create(".claude")
  use_i18n_skill()

  # Act
  use_i18n_skill()

  # Assert
  agents_md <- readLines("AGENTS.md")
  expect_equal(sum(grepl("shiny-i18n", agents_md)), 1)

})

test_that("use_i18n_skill does nothing when the agent prompt is cancelled", {

  # Arrange
  withr::local_dir(withr::local_tempdir())
  testthat::local_mocked_bindings(menu = function(...) 0)

  # Act
  result <- use_i18n_skill()

  # Assert
  expect_null(result)
  expect_false(file.exists("AGENTS.md"))

})

test_that("use_i18n_skill installs nothing when the custom path is left empty", {

  # Arrange
  withr::local_dir(withr::local_tempdir())
  testthat::local_mocked_bindings(menu = function(...) 4)

  # Act
  use_i18n_skill()

  # Assert
  expect_length(list.files(all.files = TRUE, no.. = TRUE), 0)

})

test_that("use_i18n_skill installs to a custom path inside the project", {

  # Arrange
  withr::local_dir(withr::local_tempdir())
  testthat::local_mocked_bindings(
    menu = function(...) 4,
    custom_skill_dir = function() "tools/skills"
  )

  # Act
  use_i18n_skill()

  # Assert
  expect_true(file.exists("tools/skills/shiny-i18n/SKILL.md"))

})

test_that("is_inside_project accepts only relative paths that stay in the project", {

  expect_true(is_inside_project("tools/skills"))
  expect_true(is_inside_project(".cursor/skills"))
  expect_false(is_inside_project("/tmp/skills"))
  expect_false(is_inside_project("~/skills"))
  expect_false(is_inside_project("C:/skills"))
  expect_false(is_inside_project("../skills"))
  expect_false(is_inside_project("tools/../../skills"))

})

test_that("install_skill_files stops when the skill cannot be written", {

  # Arrange
  withr::local_dir(withr::local_tempdir())
  writeLines("", "blocker")

  # Act and assert
  suppressWarnings(
    expect_error(install_skill_files("blocker/skills"), "Could not write")
  )

})

test_that("update_agents_md adds the pointer when AGENTS.md only mentions shiny-i18n.js", {

  # Arrange
  withr::local_dir(withr::local_tempdir())
  writeLines("Load `shiny-i18n.js` in the UI.", "AGENTS.md")

  # Act
  update_agents_md()

  # Assert
  expect_true(any(grepl("`shiny-i18n` skill", readLines("AGENTS.md"), fixed = TRUE)))

})

test_that("detect_skill_dirs only reports directories that already exist", {

  # Arrange
  withr::local_dir(withr::local_tempdir())
  dir.create(".claude")

  # Act
  detected <- detect_skill_dirs()

  # Assert
  expect_equal(unname(detected), ".claude/skills")

})

test_that("detect_skill_dirs is empty when neither agent directory exists", {

  # Arrange
  withr::local_dir(withr::local_tempdir())

  # Act
  detected <- detect_skill_dirs()

  # Assert
  expect_length(detected, 0)

})

test_that("install_skill_files writes SKILL.md into every given directory", {

  # Arrange
  withr::local_dir(withr::local_tempdir())
  skill_dirs <- c(claude = ".claude/skills", agents = ".agents/skills")

  # Act
  install_skill_files(skill_dirs)

  # Assert
  expect_true(file.exists(".claude/skills/shiny-i18n/SKILL.md"))
  expect_true(file.exists(".agents/skills/shiny-i18n/SKILL.md"))

})

test_that("update_agents_md creates AGENTS.md with the pointer when missing", {

  # Arrange
  withr::local_dir(withr::local_tempdir())

  # Act
  update_agents_md()

  # Assert
  expect_true(any(grepl("shiny-i18n", readLines("AGENTS.md"))))

})

test_that("update_agents_md does not duplicate the pointer on repeat calls", {

  # Arrange
  withr::local_dir(withr::local_tempdir())
  update_agents_md()

  # Act
  update_agents_md()

  # Assert
  expect_equal(sum(grepl("shiny-i18n", readLines("AGENTS.md"))), 1)

})
