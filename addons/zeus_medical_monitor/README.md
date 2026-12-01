# ACM Zeus Medical Monitor

A standalone ACM addon component. In Zeus, place the **ACM Medical > Medical Status Monitor** module directly onto an infantry casualty. The hint is refreshed locally on the Zeus client whose curator placed the module.

## Integration

Copy this folder into the ACM repository as:

`addons/zeus_medical_monitor/`

The PBO prefix must remain `x\ACM\addons\zeus_medical_monitor` (the included `$PBOPREFIX$` already contains this value). Build it using the same HEMTT workflow as the other ACM addons.

## Header integration

The SQF functions include the fork's central header:

`\x\ACM\addons\main\script_macros.hpp`

This header includes ACE's medical-engine macro definitions and provides ACM helpers such as `GET_EFF_BLOOD_VOLUME`, `GET_AIRWAYSTATE`, `GET_BREATHINGSTATE`, `GET_OXYGEN`, `GET_RESPIRATION_RATE`, `GET_PLATELET_COUNT`, `GET_MAP_PATIENT`, `GET_VASOCONSTRICTION`, `GET_INTERNAL_BLEEDRATE`, `GET_HEMOTHORAX_BLEEDRATE`, `GET_CAPILLARYDAMAGE_BLEEDRATE`, `GET_AIRWAY_INFLAMMATION`, `GET_LUNG_TISSUEDAMAGE`, `GET_CAPILLARY_DAMAGE`, `GET_EXPOSURE_BREATHINGSTATE`, `HAS_PULSE`, `HAS_AIRWAY_SPASM`, `IS_EXPOSED`, `IS_EXPOSED_EXT`, `IS_CONTAMINATED`, `IS_EXPOSEDTO`, `IS_BLINDED`, and `IN_CRITICAL_STATE`.

It also reads the named ACM variables used by `addons/airway/functions/fnc_getAirwayState.sqf`, `addons/breathing/functions/fnc_getBreathingState.sqf`, and `addons/circulation/functions/fnc_AED_AnalyzeRhythm.sqf` using `QEGVAR(...)` keys. It does **not** scan `allVariables`.

## Numeric readings

Every numeric value has a one-second sample cadence and a rolling ten-second net-change trend. During warm-up, the displayed interval is the actual shorter period available.

- SpO2
- ACE blood volume and ACM effective blood volume (kept distinct)
- Heart rate
- Systolic, diastolic and mean arterial pressure
- Respiratory rate and end-tidal CO2
- Platelet reserve (ACM scale)
- Internal, hemothorax and capillary-damage bleeding rates (ACM rate units)
- Calculated airway and breathing function scores
- Airway inflammation, lung-tissue damage, capillary damage and vasoconstriction (ACM scales)
- Hemothorax fluid volume
- CBRN breathing-ability factor and buildup for CS, chlorine, sarin and lewisite

Trend output shows the direction and absolute difference between the oldest retained sample and the latest sample; it is not a forecast.

## State readings

- Alive/deceased and conscious/unconscious
- Cyanosis severity derived from ACM's documented SpO2 thresholds
- Cardiac arrest, pulse, rhythm (sinus, asystole, VF, PVT, VT, PEA, CPR, or N/A), and ACM critical-vitals flag
- Internal bleeding presence
- Airway reflex (when unconscious), blood/vomit obstruction, airway collapse and airway spasm
- Pneumothorax, tension pneumothorax and hemothorax
- CBRN exposure, external exposure, contamination, hazard-specific exposure (CS, chlorine, sarin, lewisite) and blindness

The central macro header provides a platelet-count value but no independent coagulation-state getter; the monitor therefore reports platelet reserve and does not invent a separate coagulation-failure flag.

## Deliberately excluded

Individual wounds and bandaging, tourniquets, fractures/splints, IV/IO access and fluid bags, and active medication listings are not displayed.

## Locality and Zeus activation

A postInit function polls for the local player's assigned curator logic and registers a `CuratorObjectPlaced` event handler on that logic. This curator event is local to the machine controlling that Zeus instance. When that Zeus places this module, the handler reads its attached unit, deletes the temporary module object and starts/replaces the local hint loop. No report state is broadcast and the addon does not use `remoteExec`.

## Source/API notes

The macro and variable names were checked against the public ACM `main` branch at package revision time. Relevant source files:

- `addons/main/script_macros.hpp`
- `addons/airway/functions/fnc_getAirwayState.sqf`
- `addons/breathing/functions/fnc_getBreathingState.sqf`
- `addons/breathing/functions/fnc_getEtCO2.sqf`
- `addons/circulation/functions/fnc_getMAP.sqf`
- `addons/circulation/functions/fnc_getInternalBleedingRate.sqf`
- `addons/circulation/functions/fnc_AED_AnalyzeRhythm.sqf`
- `addons/cbrn/ACM_CBRN_Hazards.hpp`

The package has not been compiled with HEMTT or tested in Arma 3. Verify the addon in a local test mission, especially that the curator can attach the module directly to a unit in the exact ACM revision used by your fork.
