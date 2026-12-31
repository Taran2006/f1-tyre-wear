# How fast do Formula 1 tyres wear out?

**On an average 2026 track, tyres lost about 0.03 seconds a lap once fuel is accounted for, or about 0.7 seconds after 20 laps.** Barcelona was the hardest track on tyres, at 0.12 seconds a lap. The soft, medium and hard tyres were too close to call.

The data covers all 23 races of 2026 (26,907 laps) and comes from [OpenF1](https://openf1.org). Wear here means lap time lost as a tyre gets older, which F1 teams call degradation.

![Tracks ranked by the seconds lost per lap of tyre age. Barcelona is first at 0.12 and Las Vegas is last, below zero.](charts/track_wear.png)

## Why fuel matters

A car burns fuel all race, so it gets lighter and speeds up. That hides the wear. With tyre age alone, tyres even seem to get faster as they age. Adding lap number to the regression takes the fuel effect out.

| Seconds lost per lap of tyre age | Laps | Tyre age alone | Fuel taken out | 95% range |
|---|---:|---:|---:|---:|
| Soft | 5,840 | −0.009 | 0.017 | 0.000 to 0.036 |
| Medium | 7,030 | −0.014 | 0.025 | 0.013 to 0.039 |
| Hard | 8,159 | −0.005 | 0.022 | 0.012 to 0.038 |

- **No tyre is clearly best, because the ranges overlap.** The soft tyre's low number doesn't make it the toughest. Teams raced it more at tracks that are easy on tyres, and the hard tyre more at tough ones.
- **All three are below 0.03** because each model uses one fuel effect for every track. The 0.03 comes from measuring each race on its own, then averaging the 22 tracks.

![Seconds lost as the soft, medium and hard tyres get older. All three lines rise at similar rates.](charts/tyre_wear.png)

## How it works

1. **Python** downloads the laps, tyres, pit stops and drivers for every race.
2. **SQL** joins each lap to its tyre and labels the laps to leave out.
3. **R** compares each lap with that driver's median lap in the same race. Then it runs a regression on tyre age and lap number, once for each tyre and once for each track.

| Laps left out | Number |
|---|---:|
| First lap | 504 |
| Into the pits | 932 |
| Out of the pits | 903 |
| No lap time | 86 |
| Wet-weather tyre | 462 |
| Tyre not known | 1 |
| Tyre record misses a pit stop | 1,465 |
| Kuala Lumpur, where only 2 drivers had a full tyre record | 47 |
| More than 7% slower than the driver's median, mostly when the whole field slowed down | 1,478 |
| **Laps used** | **21,029** |

The biggest problem was 31 tyre records, 20 of them from Kuala Lumpur, that missed a pit stop and listed new tyres as old ones. Leaving them in would have cut the soft tyre's number from 0.017 to 0.007.

## How it was checked

- Every join kept all 26,907 laps. The 85 laps that match no tyre are drivers' unfinished last laps.
- Cars on the same lap of a race have burned about the same fuel. Comparing them with each other gives 0.033, close to the 0.034 from the track models (95% range 0.019 to 0.049).

## What it can't prove

- Teams choose when to stop. They changed tyres sooner at tough tracks, so very worn tyres are rare in the data.
- Drivers look after their tyres, and traffic slows cars down. This project measures neither.
- Lap number stands for everything that changes during a race, not only fuel.
- "Soft" means a different tyre at different tracks. The C3 was the hard tyre in Australia and the soft tyre in Britain.
- São Paulo, Montréal and Las Vegas came out below zero. Something else outweighed the wear there, and this method can't say what.

## Extra: the top two in Montréal

Antonelli won and Hamilton finished second. Their fastest laps were 0.36 seconds apart. Antonelli was as fast or faster at every slow corner, and Hamilton had the higher top speed, 336 km/h against 327.

![Speed around the lap for Antonelli and Hamilton in Montréal](charts/montreal_speed.png)

## Run it yourself

You need Python with pandas, and R with tidyverse. Run these from the project folder. It takes about five minutes, mostly for the download.

```
python code/1_download_data.py
python code/2_clean_laps.py
Rscript code/3_tyre_wear.R
python code/4_montreal_data.py
Rscript code/5_charts.R
```

The data isn't included, because the first file downloads it again.

## Tools and credits

Solo project, December 2026. Built with Python (pandas), SQL (SQLite), R (tidyverse) and Claude, which wrote the code.

The data comes from [OpenF1](https://openf1.org), a free and unofficial source. This is an unofficial learning project, and it isn't connected to Formula 1, the FIA or any team.
