# Simulating EWARS forms. The truth (real cases, who is sick where) is generated first, then
# filtered through access, facility closures and missing forms to give the data an analyst sees.

#' Governorates and syndromes used in the simulation
#'
#' Gaza has five governorates. EWARS counts several syndromes (groups of
#' symptoms): acute respiratory infection (ARI), acute watery diarrhoea (AWD),
#' acute jaundice syndrome (AJS) and bloody diarrhoea.
#'
#' @format Character vectors.
#' @name ewars_names
#' @export
ewars_govs <- c("North Gaza", "Gaza", "Deir Al-Balah", "Khan Younis", "Rafah")

#' @rdname ewars_names
#' @export
ewars_syndromes <- c("ari", "awd", "ajs", "bloody_diarrhoea")

#' Weeks covered by the simulation
#'
#' @return Dates of the Monday that starts each week, 16 October 2023 to 26 May 2025.
#' @export
ewars_weeks <- function() {
  # One date per week, every 7 days
  seq(as.IDate("2023-10-16"), as.IDate("2025-05-26"), by = 7)
}

#' Weeks that contain a public holiday
#'
#' Eid and New Year weeks, when fewer forms are sent in.
#'
#' @return Dates of the Monday that starts each holiday week.
#' @export
ewars_holidays <- function() {
  as.IDate(c("2023-12-25", "2024-04-08", "2024-06-17", "2024-12-30", "2025-03-31"))
}

#' Share of Gaza's population living in each governorate, by week
#'
#' A stylised story of displacement: people move south in late 2023, into
#' Rafah by February 2024, out of Rafah in May 2024, and partly back north
#' during the January 2025 ceasefire.
#'
#' @param weeks Dates of the Monday that starts each week.
#' @return A matrix with one row per week and one column per governorate. Each row sums to 1.
#' @export
pop_shares <- function(weeks) {
  # Shares at a handful of dates (columns follow ewars_govs)
  anchors <- data.table::data.table(
    date = as.IDate(c("2023-10-16", "2023-12-25", "2024-02-12", "2024-05-27",
                      "2024-11-04", "2025-02-03", "2025-05-26")),
    rbind(c(.17, .33, .14, .19, .17), c(.08, .22, .22, .22, .26), c(.06, .18, .16, .10, .50),
          c(.06, .18, .40, .30, .06), c(.03, .17, .42, .32, .06), c(.10, .33, .27, .24, .06),
          c(.08, .30, .30, .28, .04)))

  # Join the dots linearly between those dates, one governorate at a time
  sh <- sapply(2:6, function(k) stats::approx(anchors$date, anchors[[k]], xout = weeks, rule = 2)$y)

  # Make sure each week's shares add up to exactly 1
  sh / rowSums(sh)
}

#' Simulated conflict intensity by governorate and week
#'
#' Invented, not real data. Each governorate gets a slowly wandering baseline
#' (a random walk that is pulled back towards zero) plus a few stylised
#' episodes: heavy fighting in the north in late 2023, in Khan Younis in early
#' 2024 and in Rafah in May 2024, and a dip everywhere during the January to
#' March 2025 ceasefire. The result is standardised over all cells to have mean 0 and
#' standard deviation 1, so an effect "per SD" means per one unit of this scale.
#'
#' @param weeks Dates of the Monday that starts each week.
#' @return A matrix with one row per week and one column per governorate.
#' @export
conflict_z <- function(weeks) {
  T <- length(weeks); G <- length(ewars_govs)

  # A bump that peaks at date `peak` and fades over about `width` days
  bump <- function(peak, width) exp(-0.5 * (as.numeric(weeks - as.IDate(peak)) / width)^2)

  # Wandering baseline per governorate: this week = 0.85 x last week + a random nudge
  z <- sapply(1:G, function(g) {
    x <- numeric(T)
    for (t in 2:T) x[t] <- 0.85 * x[t - 1] + stats::rnorm(1, 0, 0.35)
    x
  })

  # Stylised episodes (columns: North Gaza, Gaza, Deir Al-Balah, Khan Younis, Rafah)
  z[, 1] <- z[, 1] + 2.5 * bump("2023-11-20", 30)
  z[, 2] <- z[, 2] + 2.0 * bump("2023-11-20", 30)
  z[, 4] <- z[, 4] + 2.5 * bump("2024-02-05", 25)
  z[, 5] <- z[, 5] + 2.5 * bump("2024-05-20", 18)

  # Ceasefire: everywhere drops for 19 January to 18 March 2025
  z <- z - 2 * (weeks >= as.IDate("2025-01-20") & weeks <= as.IDate("2025-03-17"))

  # Standardise over all cells
  (z - mean(z)) / stats::sd(z)
}

#' Scenarios: what conflict does in the simulated world
#'
#' Each scenario sets how strongly conflict changes things. Effects are per SD
#' of local conflict intensity.
#' * `beta`: log-odds that a facility sends in its weekly form (reporting)
#' * `kappa`: log-odds that an open facility closes that week (reporting)
#' * `gamma`: log-odds that a sick person reaches a facility (access; hits every syndrome and every other visit)
#' * `delta`: log of true incidence, one value per syndrome (real disease)
#' * `lambda`: log of the mean delay in sending the form (reporting)
#' * `eta`: log of other (non-syndrome) consultations, for example injuries
#'
#' @return A named list of scenarios: none, reporting, access, disease, all, all_injuries.
#' @export
ewars_scenarios <- function() {
  zero <- c(0, 0, 0, 0)
  list(
    none      = list(beta = 0, kappa = 0, gamma = 0, delta = zero, lambda = 0, eta = 0),
    reporting = list(beta = -0.8, kappa = 1, gamma = 0, delta = zero, lambda = 0.5, eta = 0),
    access    = list(beta = 0, kappa = 0, gamma = -0.5, delta = zero, lambda = 0, eta = 0),
    disease   = list(beta = 0, kappa = 0, gamma = 0, delta = c(0.1, 0.3, 0.3, 0.3), lambda = 0, eta = 0),
    all       = list(beta = -0.8, kappa = 1, gamma = -0.5, delta = c(0.1, 0.3, 0.3, 0.3), lambda = 0.5, eta = 0),
    all_injuries = list(beta = -0.8, kappa = 1, gamma = -0.5, delta = c(0.1, 0.3, 0.3, 0.3), lambda = 0.5, eta = 0.2)
  )
}

#' Simulate weekly EWARS forms and the truth behind them
#'
#' Builds facilities, simulates conflict, true cases, how many sick people reach a
#' facility, which facilities are open, which forms are sent and how late.
#' Returns the forms in the shape of a WHO export (one row per facility-week)
#' together with the truth.
#'
#' @param par One scenario from [ewars_scenarios()].
#' @param n_sites Number of facilities.
#' @param seed Random seed, so the same inputs give the same data.
#' @param holidays Dates of the Monday that starts each holiday week.
#' @param pop_total Total population of Gaza.
#' @param size Spread of the counts: smaller means noisier (negative binomial size).
#' @return A list: `forms` (what an analyst sees), `truth` (true cases by governorate,
#'   week and syndrome), `z` (conflict), `pop` (population) and `par`.
#' @export
simulate_ewars <- function(par, n_sites = 100, seed = 1, holidays = ewars_holidays(),
                           pop_total = 2.1e6, size = 20) {
  # Same seed, same dataset
  set.seed(seed)
  govs <- ewars_govs; syn_names <- ewars_syndromes
  weeks <- ewars_weeks()
  T <- length(weeks); G <- length(govs); S <- length(syn_names)

  # Conflict and population for every governorate and week
  z <- conflict_z(weeks)
  pop <- pop_total * pop_shares(weeks)

  # Facilities: governorate, partner organisation and size (capacity)
  site <- data.table::data.table(
    location_id = 1000 + seq_len(n_sites),
    g = sample(G, n_sites, replace = TRUE, prob = c(.12, .30, .20, .22, .16)),
    org = sample(10, n_sites, replace = TRUE),
    cap = stats::rlnorm(n_sites, 0, 0.5))

  # Each partner organisation is a bit better or worse at sending forms
  org_eff <- stats::rnorm(10, 0, 0.5)

  # Facilities close more in heavy-conflict weeks and reopen at a constant rate
  open <- matrix(0L, n_sites, T)
  open[, 1] <- 1L
  for (t in 2:T) {
    p_close <- stats::plogis(-4 + par$kappa * z[t, site$g])
    open[, t] <- ifelse(open[, t - 1] == 1, stats::rbinom(n_sites, 1, 1 - p_close), stats::rbinom(n_sites, 1, 0.15))
  }

  # True weekly cases: population x a slowly drifting rate x a conflict effect on disease
  base <- log(c(0.012, 0.006, 0.0008, 0.0001))
  log_rate <- sapply(1:S, function(s) base[s] + cumsum(c(0, stats::rnorm(T - 1, 0, 0.04))))
  truth <- data.table::CJ(t = 1:T, g = 1:G, s = 1:S)
  truth[, cases := pop[cbind(t, g)] * exp(log_rate[cbind(t, s)] + par$delta[s] * z[cbind(t, g)])]

  # Share of sick people who reach a facility: falls with conflict and with the capacity left open
  open_cap <- sapply(1:G, function(g) colSums(open[site$g == g, , drop = FALSE] * site$cap[site$g == g]))
  tot_cap <- sapply(1:G, function(g) sum(site$cap[site$g == g]))
  access <- stats::plogis(stats::qlogis(0.7) + par$gamma * z) * sqrt(open_cap / rep(tot_cap, each = T))

  # One row per open facility-week
  sw <- data.table::CJ(i = seq_len(n_sites), t = 1:T)
  sw[, `:=`(g = site$g[i], cap = site$cap[i], open = open[cbind(i, t)])]
  sw <- sw[open == 1]

  # Each open facility sees its share of the governorate's patients, in proportion to its size
  sw[, share := cap / open_cap[cbind(t, g)]]

  # Observed counts for each syndrome
  true_arr <- array(truth$cases, c(S, G, T))
  for (s in 1:S) {
    mu <- true_arr[cbind(s, sw$g, sw$t)] * access[cbind(sw$t, sw$g)] * sw$share
    data.table::set(sw, j = paste0(syn_names[s], "_cases"), value = stats::rnbinom(nrow(sw), size = size, mu = mu))
  }

  # Other consultations (anything that is not one of the four syndromes)
  other <- stats::rnbinom(nrow(sw), size = size,
                          mu = pop[cbind(sw$t, sw$g)] * 0.03 * exp(par$eta * z[cbind(sw$t, sw$g)]) *
                            access[cbind(sw$t, sw$g)] * sw$share)
  sw[, total_cases_assessed := other + rowSums(.SD), .SDcols = paste0(syn_names, "_cases")]

  # Was the form sent? Less likely with conflict, for weak organisations and in holiday weeks
  p_sub <- stats::plogis(stats::qlogis(0.85) + par$beta * z[cbind(sw$t, sw$g)] +
                           org_eff[site$org[sw$i]] - 1 * (weeks[sw$t] %in% holidays))
  sw[, submitted := stats::rbinom(.N, 1, p_sub)]

  # How many days after the week ended did it arrive?
  sw[, delay := 1L + stats::rnbinom(.N, size = 2, mu = exp(log(2) + par$lambda * z[cbind(t, g)]))]

  # Keep only forms that were sent and give them WHO-like column names
  sub <- sw[submitted == 1]
  final_open <- open[, T]
  forms <- sub[, .(
    epi_week = as.integer(format(weeks[t], "%V")), epi_year = as.integer(format(weeks[t], "%G")),
    data_date = weeks[t] + 6L, submitted_date = weeks[t] + 6L + delay,
    location_id = site$location_id[i], `Governorate Name EN` = govs[g],
    `Organization acronym` = paste0("ORG", site$org[i]),
    `Location EWARS Status` = ifelse(final_open[i] == 1, "Active", "Inactive"),
    total_cases_assessed)]
  forms <- cbind(forms, sub[, paste0(syn_names, "_cases"), with = FALSE])

  # Label the truth and tidy the conflict and population tables
  truth[, `:=`(week_start = weeks[t], governorate = govs[g], syndrome = syn_names[s])]
  list(forms = forms[],
       truth = truth[, .(week_start, governorate, syndrome, cases)],
       z = data.table::data.table(week_start = rep(weeks, G), governorate = rep(govs, each = T), z = as.vector(z)),
       pop = data.table::data.table(week_start = rep(weeks, G), governorate = rep(govs, each = T), pop = as.vector(pop)),
       par = par)
}
