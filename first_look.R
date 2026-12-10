library(tidyverse)

otp <- read_csv("data/otp_simulated_january.csv")
ridership <- read_csv("data/ridership_simulated_january.csv")

nrow(otp)
nrow(ridership)

glimpse(otp)
problems(otp)

glimpse(ridership)
problems(ridership)

colSums(is.na(otp))
colSums(is.na(ridership))

summary(otp$Delay.Sec)

sum(otp$Delay.Sec > 1800)   # more than 30 min late
sum(otp$Delay.Sec < -600)   # more than 10 min early

otp %>% distinct(Date, Route, Trip) %>% nrow()
otp %>% distinct(Date, RunId) %>% nrow()

