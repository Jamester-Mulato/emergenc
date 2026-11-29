# 911 owns emergency dispatch; EmergenC coordinates LGU support

EmergenC began as a coordination workspace that could dispatch transport. The
product decision is now explicit: **911 is the dispatch owner for emergencies.**
EmergenC does not present itself as a PSAP or a second CAD. It carries verified
information, records 911 referrals, and coordinates the support the LGU actually
owns — barangay rescue, welfare, LGU transport, and local follow-up.

Cases therefore carry `dispatch_owner` (`911`, `lgu`, `partner`),
`handoff_channel`, and `external_ref`. LGU SLAs measure LGU acknowledgement and
coordination, not 911 dispatch time. The citizen app makes **Call 911** the
primary SOS action; the secondary action asks the LGU for local support.

**Consequences:** the LGU command center must not claim to dispatch medical
emergencies; the unit registry contains LGU units only; a case can exist as a
911 referral with no LGU assignment; reports and analytics distinguish the 911
channel from LGU coordination. The model can still record a 911 handoff without
integrating with the 911 system at launch.
