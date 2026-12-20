library(haven)

ir <- read_dta("C:/Users/User/Downloads/GHIR8CDT/GHIR8CFL.DTA")
dim(ir)

# Find the screening questions by searching the variable labels
labs <- vapply(ir, function(x) {
  l <- attr(x, "label")
  if (is.null(l)) NA_character_ else l
}, character(1))

hits <- labs[grepl("cervi|breast|pap|smear|HPV|screen", labs, ignore.case = TRUE)]
data.frame(variable = names(hits), label = unname(hits))

table(as_factor(ir$v484a), useNA = "ifany")
table(as_factor(ir$v484b), useNA = "ifany")

summary(ir$v012[!is.na(ir$v484a)])
summary(ir$v012[!is.na(ir$v484b)])

library(survey)

# Outcomes: 1 = yes, 0 = no, 8 ("don't know") becomes missing
ir$cervical_screen <- ifelse(ir$v484b == 1, 1, ifelse(ir$v484b == 0, 0, NA))
ir$breast_exam     <- ifelse(ir$v484a == 1, 1, ifelse(ir$v484a == 0, 0, NA))

# Analytic sample: women aged 25-49
ir_s <- subset(ir, v012 >= 25)
nrow(ir_s)
table(ir_s$cervical_screen, useNA = "ifany")
table(ir_s$breast_exam, useNA = "ifany")

# Weighted national prevalence
ir_s$wt <- ir_s$v005 / 1000000
options(survey.lonely.psu = "adjust")
des <- svydesign(ids = ~v021, strata = ~v022, weights = ~wt,
                 data = ir_s, nest = TRUE)
svymean(~cervical_screen + breast_exam, des, na.rm = TRUE)

# Women and screened women per cluster
ir_s$one <- 1
n_women  <- tapply(ir_s$one, ir_s$v001, sum)
n_cerv   <- tapply(ir_s$cervical_screen, ir_s$v001, sum, na.rm = TRUE)
n_breast <- tapply(ir_s$breast_exam, ir_s$v001, sum, na.rm = TRUE)
length(n_women)
summary(as.numeric(n_women))
summary(as.numeric(n_cerv))
summary(as.numeric(n_breast))


library(sf)   # if this errors: install.packages("sf") first

gps <- st_read("C:/Users/User/Downloads/GHGE8AFL/GHGE8AFL.shp")
nrow(gps)
names(gps)
summary(gps$LATNUM)
summary(gps$LONGNUM)

# Cluster-level counts, women aged 25-49
ir_s$DHSCLUST <- as.numeric(ir_s$v001)
ir_s$cerv_yes <- ifelse(is.na(ir_s$cervical_screen), 0, ir_s$cervical_screen)
ir_s$cerv_n   <- ifelse(is.na(ir_s$cervical_screen), 0, 1)
ir_s$cv_wt_yes <- ir_s$wt * ir_s$cerv_yes
ir_s$cv_wt_n   <- ir_s$wt * ir_s$cerv_n
ir_s$br_wt_yes <- ir_s$wt * ir_s$breast_exam
ir_s$br_wt_n   <- ir_s$wt

clu <- aggregate(
  cbind(cerv_yes, cerv_n, breast_exam, one, cv_wt_yes, cv_wt_n, br_wt_yes, br_wt_n) ~ DHSCLUST,
  data = ir_s, FUN = sum)
names(clu) <- c("DHSCLUST", "cerv_yes", "cerv_n", "br_yes", "n_women",
                "cv_wt_yes", "cv_wt_n", "br_wt_yes", "br_wt_n")

# Attach coordinates
cl <- merge(gps[, c("DHSCLUST", "URBAN_RURA", "ADM1NAME", "LATNUM", "LONGNUM")],
            clu, by = "DHSCLUST")

nrow(cl)
sum(cl$cerv_yes); sum(cl$br_yes); sum(cl$n_women)
table(cl$URBAN_RURA)

cl_out <- st_drop_geometry(cl)

cl_out$cerv_rate <- round(100 * cl_out$cv_wt_yes / cl_out$cv_wt_n, 1)
cl_out$br_rate   <- round(100 * cl_out$br_wt_yes / cl_out$br_wt_n, 1)

cl_out <- cl_out[, c("DHSCLUST", "URBAN_RURA", "ADM1NAME", "LATNUM", "LONGNUM",
                     "n_women", "cerv_n", "cerv_yes", "cerv_rate",
                     "br_yes", "br_rate")]

dir.create("C:/Users/User/Documents/gps_working", showWarnings = FALSE)
write.csv(cl_out, "C:/Users/User/Documents/gps_working/clusters_screening.csv",
          row.names = FALSE)

head(cl_out)
summary(cl_out$cerv_rate)
summary(cl_out$br_rate)