loto <- loto_raw |>
  mutate(#agit sur les colonnes)
    date_de_tirage = lubridate::dmy(date_de_tirage), # conversion en format date. dmy=day month, year
    annee_numero_de_tirage = paste0(
      year(date_de_tirage),
      stringr::str_sub(as.character(annee_numero_de_tirage), -3)
    )
  ) |>
  rename(id = annee_numero_de_tirage)

#regardons la variable factor et sopn nb de modalités
levels(as.factor(loto$jour_de_tirage))

#solution pour nettoyer cette variable
stringr::str_trim()
loto<- loto %>% 
  mutate (jour_de_tirage = str_trim(jour_de_tirage))

# 3 jours de tirages: lundi, mercredi, samedi

#supprimer les colonnes concernant le second tirage/codes gagnants...
loto<-loto %>% 
  select(
    -contains("second_tirage"),
    -date_de_forclusion, -numero_7, -devise, -"...50",
    -contains("codes_gagnants")
  )

aws.s3::s3write_using

loto_raw <- aws.s3::s3write_using(
  x= loto,
  FUN= readr::write_delim,
  delim = ";",
  object = "diffusion/projet/input/loto.csv",
  bucket = bucket_name,
  opts = list("region" = "")
)


numeros <- loto |>
  tidyr::pivot_longer(
    cols = starts_with("boule_"),
    values_to = "numero"
  ) |>
  group_by(numero) |>
  summarise(
    nombre_sorties = n(),
    derniere_sortie = max(date_de_tirage)
  )

numeros |>
  arrange(derniere_sortie)
