# Meio Flight Times

Is that flight 1 minute or 5? See the time on the flight map before you click, even for
routes you've never flown, and get a chime before you land.

For WoW Forever. Does one job: how long each flight or boat takes. Replaces InFlight
and Nauticus.

![The flight map in Stormwind with the mouse on Sentinel Hill, never flown to: before, only its name
and cost; with Meio Flight Times, "Flight time: ~1:09, lands 12:04 AM (estimate)" under them, and
the timer bar on the flight there](docs/before-after.png)

## What it does

Every route has a time from your first flight: the times come from the game's own flight
paths, and each flight you take is timed leg by leg so they get closer to your own.

- Flight time on the flight map's tooltip, marked `~` (estimate) for a route you haven't
  flown
- Every time at once: `/meioflighttimes labels on` (or Times on map in Settings) puts the
  flight time under every point you can fly to. Off by default

![Eastern Kingdoms on the flight map in Stormwind, a time under each point: Ironforge ~4:19,
Lakeshire ~1:53, Sentinel Hill ~1:09, and Darkshire 1:50, already flown](docs/labels.png)

- Names the flight point worth learning when a route detours: "Learn Talrendis Point
  (Azshara): ~6:10, 7:10 faster", and marks it on the flight map
- The clock time you land at, on the tooltip and the timer bar, in realm or local time as
  your minimap clock shows it
- A timer bar while flying, counting down to landing (move it with Edit Mode's Timer Bars)
- A chime just before you land, flashing the taskbar if the game is in the background
- Stays right when a newly learned flight point changes a route
- Frequent Flier: after your first flight, estimates use the speed you really fly at
- With FlareUI's Flight Timer bar on, fills that bar instead
- Tells your group where you're flying and when you land, if you want (off until you turn
  it on)
- Boats and zeppelins: stand by a pier and a bar counts down to the next departure for each
  route leaving it; the minimap's addon button lists every dock's next departure. Each
  route is timed the first time you ride it (from leaving or arriving at a pier), or from
  Nauticus's saved schedules if you had it

![Pier timers on Auberdine's quay: Stormwind Harbor leaving in 0:11, Menethil Harbor due in
1:29, Rut'Theran Village leaving in 0:40, and the timetable of every dock on the continent
under them](docs/boats.png)

`/meioflighttimes chime off` turns the chime off (`on`, or a number of seconds before
landing, to change it). `/meioflighttimes announce on` posts "Stormwind -> Darkshire,
lands in ~1:50" to party, raid or instance chat at every take-off in a group;
`/meioflighttimes tell` posts the time left mid-flight. `/meioflighttimes stats` shows
what has been learned, `/meioflighttimes forget confirm` starts over (`/flighttimes` works too).
`/meioflighttimes boats` prints the boat and zeppelin timetable, `boats off` hides the pier
timers, `boats reset` puts them back in place (drag to move). New and off for now:
`boats map on` and `boats minimap on` show each timed boat sailing on the world map and
minimap, with where it's going and when it arrives on hover. New extras start off.

Settings: Esc > Options > AddOns > MeioFlightTimes, or `/meioflighttimes`;
`/meioflighttimes help` lists the commands.

## Install

Use your addon manager (CurseForge, Wago), or unzip a GitHub release into
`World of Warcraft\_forever_\Interface\AddOns` and restart WoW fully.

## Feedback

Bugs, ideas or just a thumbs up: leave a comment on the CurseForge or Wago page you got it from. [GitHub issues](https://github.com/MeioNeiz/MeioFlightTimes/issues) are welcome too.

## More Meio addons

[Meio Trainer Compare](https://www.curseforge.com/wow/addons/trainercompare) | [Meio Next Stop](https://www.curseforge.com/wow/addons/leavebutton) | [Meio Auto Rank](https://www.curseforge.com/wow/addons/meio-autorank) | [Meio Meter Hover](https://www.curseforge.com/wow/addons/meterhover) | [Meio Map](https://addons.wago.io/addons/meiomap) | [Meio Alts](https://addons.wago.io/addons/meioalts) | [Meio DPS](https://addons.wago.io/addons/meiodps) | [Meio Nameplates](https://addons.wago.io/addons/meioplates) | [Meio Hub](https://addons.wago.io/addons/meiohub) | [Meio Pets](https://addons.wago.io/addons/meiopets) | [Meio Stats](https://addons.wago.io/addons/meiostats) | [Meio Bags](https://addons.wago.io/addons/meiobags) | [Meio Fixes](https://addons.wago.io/addons/meiofixes) | [Meio Tooltips](https://addons.wago.io/addons/meiotooltipfold) | [Meio Autorun](https://addons.wago.io/addons/meioautorunturn) | [Meio Mail](https://addons.wago.io/addons/meiomail) | [Meio QoL](https://addons.wago.io/addons/meioqol) | [Meio TSM Browse](https://addons.wago.io/addons/tsmbrowse) | [Meio Shards](https://addons.wago.io/addons/meioshards) | [Meionomics](https://www.curseforge.com/wow/addons/meionomics) | [Meio Spike Check](https://addons.wago.io/addons/meiospikecheck) | [Meio BiS Extras](https://addons.wago.io/addons/meiobisextras) | [Meio Buff Thanks](https://addons.wago.io/addons/meiobuffthanks) | [Meio Flare Fixes](https://addons.wago.io/addons/meioflarefixes) | [Meio Flare Questie](https://addons.wago.io/addons/meioflarequestie) | [Meio Deaths](https://addons.wago.io/addons/meiodeaths) | [Meio Ding](https://addons.wago.io/addons/meioding) | [Meio Dungeons](https://addons.wago.io/addons/meiodungeons) | [Meio Errors](https://addons.wago.io/addons/meioerrors) | [Meio Escort](https://addons.wago.io/addons/meioescort) | [Meio Guild Race](https://addons.wago.io/addons/meioguildrace) | [Meio Quests](https://addons.wago.io/addons/meioquests) | [Meio Rares](https://addons.wago.io/addons/meiorares) | [Meio Rolls](https://addons.wago.io/addons/meiorolls)

## Credits

Boat and zeppelin round trips and dock timings come from
NauticusClassicResurrected (MIT, by psynct and the Nauticus authors), whose measurements and cycle maths this builds on.

## Licence

[MIT](LICENSE)
