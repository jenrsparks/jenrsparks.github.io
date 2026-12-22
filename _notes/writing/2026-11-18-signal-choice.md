---
title: Wrong Signals => Wrong Outcomes
published: false
date: 2026-12-01
kind: Essay
category: Writing
---

A few years ago, I watched a slow-moving train wreck as an organization repeatedly struggling to fix its data governance with a scattershot of solutions, never quite slowing down to understand why it was going wrong. It’s gnawed at me ever since, leaving me with a feeling of disbelief that they didn’t see what went wrong, paired with the frustration that I keep seeing these mistakes made elsewhere.

One particularly noteworthy example I saw was around improving accuracy of release timing. The organization wanted to measure how long a team spent on a release before deciding it was either successful or needed to be rolled back, with a focus on improving problem detection earlier in the cycle. The information was also used by the operations center when receiving reports of customer issues to determine if a change had gone wrong.

The analysts saw a pattern that teams were typically *scheduling* their changes to start at 08:00 AM and not actually *starting* the change until hours later, suggesting possible delays. Were teams starting on time and simply doing their paperwork later, or doing significant amounts of pre-work that was unaccounted for in the timelines? The data alone couldn't answer those questions, so the team decided that they wanted to firm up the data by driving culture to tighten the times between scheduled and actual starts. 

Taking a step back, though, why was this *actually* happening? It turned out, teams were scheduling releases that required significant manual work, which meant the engineers had to be hands-on. Because they were frequently dealing with system stability issues, triple booked meetings, and multiple projects, pinning down when they would truly be available was a challenge. To cope with that scheduling challenge, the windows for their releases were set to a full day, allowing the engineers to have maximum flexibility in when they could begin.

To improve the situation, someone in leadership reasonably said that they needed to start driving teams to schedule closer to the time that they start. There were underlying problems, sure, but the core 

*Goodhart's law (when a measure becomes a target, it ceases to be a good measure*)