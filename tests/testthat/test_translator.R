describe("Translator", {
  i18n <- Translator$new(translation_csvs_path = "data")

  it("should translate after setting translation language", {
    expect_equal(i18n$t("Hello Shiny!"), "Hello Shiny!")
    i18n$set_translation_language("pl")
    expect_equal(i18n$t("Hello Shiny!"), "Witaj Shiny!")
    i18n$set_translation_language("it")
    expect_equal(i18n$t("Hello Shiny!"), "Ciao Shiny!")
    i18n$set_translation_language("en")
    expect_equal(i18n$t("Hello Shiny!"), "Hello Shiny!")
  })

  it("should throw an error if set translation language is not in tranlation files", {
    expect_error(i18n$set_translation_language("es"), "'es' not in Translator")
  })

  it("should read only files with 'translation_' prefix", {
    withr::with_tempdir({
      write.csv(
        data.frame(en = "Hello", it = "Ciao"),
        file = file.path(getwd(), "translation_it.csv"),
        row.names = FALSE
      )
      write.csv(
        data.frame(en = "Hello", es = "Hola"),
        file = file.path(getwd(), "translation_es.csv"),
        row.names = FALSE
      )

      i18n <- Translator$new(translation_csvs_path = getwd())
      expect_equal(length(i18n$get_languages()), 3)

      write.csv(
        data.frame(en = "Hello", pl = "Cześć"),
        file = file.path(getwd(), "pl.csv"),
        row.names = FALSE
      )

      i18n <- Translator$new(translation_csvs_path = getwd())
      expect_equal(length(i18n$get_languages()), 3)
    })
  })

  it("should throw an error if all translation files don't have the same base language", {
    withr::with_tempdir({
      write.csv(
        data.frame(en = "Hello", it = "Ciao"),
        file = file.path(getwd(), "translation_it.csv"),
        row.names = FALSE
      )
      write.csv(
        data.frame(english = "Hello", es = "Hola"),
        file = file.path(getwd(), "translation_es.csv"),
        row.names = FALSE
      )

      expect_error(Translator$new(translation_csvs_path = getwd()))
    })
  })

  it("should read CSV files in the encoding given by 'encoding_csv'", {
    cases <- list(
      list(encoding = "latin1", lang = "fr", hello = "Ça va", bye = "À bientôt"),
      list(encoding = "CP1250", lang = "pl", hello = "Cześć", bye = "Do zobaczenia, żółw"),
      list(encoding = "CP1251", lang = "uk", hello = "Привіт", bye = "Побачимося, ґанок і їжак"),
      list(encoding = "SHIFT_JIS", lang = "ja", hello = "こんにちは", bye = "さようなら"),
      list(encoding = "UTF-16LE", lang = "de", hello = "Grüß dich", bye = "Tschüß")
    )
    # Locales that can't represent the characters must not lose them (#69).
    locales <- c(Sys.getlocale("LC_CTYPE"), "C")

    for (case in cases) {
      withr::with_tempdir({
        content <- paste0(
          "en,", case$lang, "\n",
          "Hello,", case$hello, "\n",
          "Bye,\"", case$bye, "\"\n"
        )
        writeBin(
          iconv(content, from = "UTF-8", to = case$encoding, toRaw = TRUE)[[1]],
          file.path(getwd(), paste0("translation_", case$lang, ".csv"))
        )

        for (locale in locales) {
          withr::with_locale(c(LC_CTYPE = locale), {
            i18n <- Translator$new(
              translation_csvs_path = getwd(),
              encoding_csv = case$encoding
            )
          })
          i18n$set_translation_language(case$lang)
          label <- paste(case$encoding, "in locale", locale)
          expect_equal(i18n$get_languages(), c("en", case$lang), label = label)
          expect_equal(
            enc2utf8(i18n$t(c("Hello", "Bye"))),
            c(case$hello, case$bye),
            label = label
          )
        }
      })
    }
  })

  it("should emit a message instead of a warning when csv config is not specified", {
    expect_no_warning(
      expect_message(
        Translator$new(translation_csvs_path = "data"),
        "You didn't specify config translation yaml"
      )
    )
  })

  it("should load csv configuration from yaml file when specified", {
    data_dir <- normalizePath("data")
    withr::with_tempdir({
      cfg_path <- file.path(getwd(), "config.yaml")
      writeLines('cultural_date_format: "%d-%m-%Y"', cfg_path)
      expect_no_warning(
        expect_no_message(
          i18n_cfg <- Translator$new(
            translation_csvs_path = data_dir,
            translation_csv_config = cfg_path
          )
        )
      )
      expect_equal(i18n_cfg$parse_date("2023-05-01"), "01-05-2023")
    })
  })
})

test_that("test Translator json", {
  i18n <- Translator$new(translation_json_path = "data/translation.json")
  expect_equal(i18n$t("Hello Shiny!"), "Hello Shiny!")
  i18n$set_translation_language("pl")
  expect_equal(i18n$t("Hello Shiny!"), "Witaj Shiny!")
  i18n$set_translation_language("en")
  expect_equal(i18n$t("Hello Shiny!"), "Hello Shiny!")
  expect_error(i18n$set_translation_language("it"), "'it' not in Translator")
})

test_that("test Translator general", {
  expect_error(Translator$new())
  expect_error(Translator$new(translation_json_path = "data/translation.json",
                              translation_csvs_path = "data"),
               "mutually exclusive")
})

test_that("init_i18n enables automatic mode", {
  i18n <- init_i18n(automatic = TRUE)

  expect_equal(i18n$set_translation_language("fr"), "fr")
  expect_equal(i18n$get_translation_language(), "fr")
})

test_that("test vector translations", {
  i18n <- Translator$new(translation_json_path = "data/translation.json")
  expect_equal(i18n$t(c("Hello Shiny!")), "Hello Shiny!")
  i18n$set_translation_language("pl")
  expect_equal(i18n$t(c("Hello Shiny!")), "Witaj Shiny!")
  expect_warning(i18n$t(c("Hello Shiny!", "Text")))
  expect_equal(i18n$t(c("Hello Shiny!", "Text")), c("Witaj Shiny!", "Text"))
  expect_equal(i18n$t(c("Hello Shiny!", "Text", "Frequency")),
               c("Witaj Shiny!", "Text", "Częstotliwość"))
  expect_warning(i18n$t(c("Hello Shiny!", "X")),
                 regexp = "'X' translation does not exist.")
})

test_that("keys are matched exactly and NA passes through unchanged", {
  withr::with_tempdir({
    write.csv(
      data.frame(en = c("NASO", "Hello world", "one"),
                 fr = c("OSAN", "Bonjour le monde", "un")),
      file = file.path(getwd(), "translation_fr.csv"),
      row.names = FALSE
    )
    i18n <- suppressWarnings(Translator$new(translation_csvs_path = getwd()))
    i18n$set_translation_language("fr")

    expect_no_warning(expect_identical(i18n$t(NA_character_), NA_character_))
    expect_no_warning(expect_identical(i18n$t(NA), NA_character_))
    expect_warning(
      expect_identical(i18n$t("Hello"), "Hello"),
      "'Hello' translation does not exist."
    )
    expect_warning(
      expect_identical(i18n$t(c("one", NA, "x")), c("un", NA, "x")),
      "'x' translation does not exist."
    )
  })
})
