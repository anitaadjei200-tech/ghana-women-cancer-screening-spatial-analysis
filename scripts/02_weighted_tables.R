library(haven)
library(survey)

ir <- read_dta("C:/Users/User/Downloads/GHIR8CDT/GHIR8CFL.DTA")

ir$cervical_screen <- ifelse(ir$v484b == 1, 1, ifelse(ir$v484b == 0, 0, NA))
ir$breast_exam     <- ifelse(ir$v484a == 1, 1, ifelse(ir$v484a == 0, 0, NA))

ir_s <- subset(ir, v012 >= 25)
ir_s$wt <- ir_s$v005 / 1000000

ir_s$age_grp <- droplevels(as_factor(ir_s$v013))
ir_s$educ    <- droplevels(as_factor(ir_s$v106))
ir_s$wealth  <- droplevels(as_factor(ir_s$v190))
ir_s$resid   <- droplevels(as_factor(ir_s$v025))

options(survey.lonely.psu = "adjust")
des <- svydesign(ids = ~v021, strata = ~v022, weights = ~wt,
                 data = ir_s, nest = TRUE)

tab <- function(var) {
  f <- as.formula(paste0("~", var))
  a <- svyby(~cervical_screen, f, des, svymean, na.rm = TRUE, vartype = "ci")
  b <- svyby(~breast_exam,     f, des, svymean, na.rm = TRUE, vartype = "ci")
  data.frame(variable = var, group = as.character(a[[1]]),
             cervical_pct = round(100 * a$cervical_screen, 1),
             cerv_lo = round(100 * a$ci_l, 1), cerv_hi = round(100 * a$ci_u, 1),
             breast_pct = round(100 * b$breast_exam, 1),
             br_lo = round(100 * b$ci_l, 1), br_hi = round(100 * b$ci_u, 1),
             n = as.vector(table(ir_s[[var]])[as.character(a[[1]])]))
}

res <- do.call(rbind, lapply(c("age_grp", "educ", "wealth", "resid"), tab))
print(res, row.names = FALSE)

write.csv(res, "C:/Users/User/Documents/screening_tables.csv", row.names = FALSE)