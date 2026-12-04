#include "..\script_component.hpp"

/*
    Starts or replaces the medical report on this Zeus client only.
*/

params ["_target"];

if (!hasInterface || {isNull _target}) exitWith {};

// Make sure Zeus is currently open.
private _zeusDisplay = findDisplay 312;

if (isNull _zeusDisplay) exitWith {
    WARNING("Cannot start medical monitor: Zeus display not found.");
};

// Increment the report generation.
// This invalidates any previously running report.
private _generation = (
    uiNamespace getVariable [QGVAR(monitor_reportGeneration), 0]
) + 1;

uiNamespace setVariable [
    QGVAR(monitor_reportGeneration),
    _generation
];

private _startedAt = diag_tickTime;

// Register cleanup when Zeus closes.
if (
    (uiNamespace getVariable [QGVAR(monitor_curatorUnloadEH), -1]) < 0
) then {
    private _unloadEH = _zeusDisplay displayAddEventHandler [
        "Unload",
        {
            params ["_display", "_exitCode"];

            // Invalidate the currently running report.
            private _generation = uiNamespace getVariable [
                QGVAR(monitor_reportGeneration),
                0
            ];

            uiNamespace setVariable [
                QGVAR(monitor_reportGeneration),
                _generation + 1
            ];

            uiNamespace setVariable [
                QGVAR(monitor_reportControl),
                controlNull
            ];

            uiNamespace setVariable [
                QGVAR(monitor_curatorUnloadEH),
                -1
            ];
        }
    ];

    uiNamespace setVariable [
        QGVAR(monitor_curatorUnloadEH),
        _unloadEH
    ];
};

// Retrieve an existing report control.
private _reportControl = uiNamespace getVariable [
    QGVAR(monitor_reportControl),
    controlNull
];

// Create the report control if necessary.
if (isNull _reportControl) then {
    _reportControl = _zeusDisplay ctrlCreate [
        "RscStructuredText",
        -1
    ];

    uiNamespace setVariable [
        QGVAR(monitor_reportControl),
        _reportControl
    ];
};

// Compact medical report beside the Zeus unit selection bar.
_reportControl ctrlSetPosition [
    safeZoneX + safeZoneW * 0.70,
    safeZoneY + safeZoneH * 0.08,
    safeZoneW * 0.18,
    safeZoneH * 0.75
];

_reportControl ctrlSetBackgroundColor [0, 0, 0, 0.65];
_reportControl ctrlSetTextColor [1, 1, 1, 1];
_reportControl ctrlShow true;
_reportControl ctrlCommit 0;

// Display an initial message.
_reportControl ctrlSetStructuredText parseText
    "<t size='1.1' color='#FFFFFF'>ACM MEDICAL MONITOR</t><br/><t color='#AAAAAA'>Collecting medical data...</t>";

_reportControl ctrlCommit 0;

// Start the report loop.
[
    _target,
    _generation,
    _startedAt,
    _zeusDisplay,
    _reportControl
] spawn {
    params [
        "_target",
        "_generation",
        "_startedAt",
        "_zeusDisplay",
        "_reportControl"
    ];

    private _history = [];
    private _events = [];
    private _previousStates = [];

    while {
        !isNull _target &&
        {!isNull _zeusDisplay} &&
        {!isNull _reportControl} &&
        {
            (uiNamespace getVariable [
                QGVAR(monitor_reportGeneration),
                -1
            ]) isEqualTo _generation
        }
    } do {
        private _now = diag_tickTime;

        // Collect current medical data.
        private _snapshot = [_target] call FUNC(monitor_getSnapshot);

        _snapshot params [
            "_numericPairs",
            "_statePairs"
        ];

        // Store numeric samples.
        private _sample = [_now];

        {
            _sample pushBack (_x select 1);
        } forEach _numericPairs;

        _history pushBack _sample;

        // Retain the last ten seconds.
        _history = _history select {
            (_now - (_x select 0)) <= 10
        };

        // Record medical-state transitions.
        if (_previousStates isNotEqualTo []) then {
            {
                _x params ["_label", "_value"];

                private _oldMatches = _previousStates select {
                    (_x select 0) isEqualTo _label
                };

                if (_oldMatches isNotEqualTo []) then {
                    private _oldValue =
                        (_oldMatches select 0) select 1;

                    if (_oldValue isNotEqualTo _value) then {
                        _events pushBack [
                            _now,
                            format [
                                "%1: %2 -> %3",
                                _label,
                                _oldValue,
                                _value
                            ]
                        ];
                    };
                };
            } forEach _statePairs;
        };

        // ACM SpO2 and effective blood volume thresholds.
        if (
            count _history >= 2 &&
            {count _numericPairs >= 3}
        ) then {
            private _previous = _history select -2;

            // SpO2 threshold crossings.
            private _oldSpO2 = _previous select 1;
            private _newSpO2 = (_numericPairs select 0) select 1;

            if (
                _oldSpO2 >= ACM_OXYGEN_UNCONSCIOUS &&
                {_newSpO2 < ACM_OXYGEN_UNCONSCIOUS}
            ) then {
                _events pushBack [
                    _now,
                    format [
                        "SpO2 crossed below %1%% (ACM unconsciousness threshold)",
                        ACM_OXYGEN_UNCONSCIOUS
                    ]
                ];
            };

            if (
                _oldSpO2 >= ACM_OXYGEN_HYPOXIA &&
                {_newSpO2 < ACM_OXYGEN_HYPOXIA}
            ) then {
                _events pushBack [
                    _now,
                    format [
                        "SpO2 crossed below %1%% (ACM hypoxia threshold)",
                        ACM_OXYGEN_HYPOXIA
                    ]
                ];
            };

            if (
                _oldSpO2 >= ACM_OXYGEN_DEATH &&
                {_newSpO2 < ACM_OXYGEN_DEATH}
            ) then {
                _events pushBack [
                    _now,
                    format [
                        "SpO2 crossed below %1%% (ACM death threshold)",
                        ACM_OXYGEN_DEATH
                    ]
                ];
            };

            // Effective blood volume threshold crossings.
            private _oldEffectiveBlood = _previous select 3;
            private _newEffectiveBlood = (_numericPairs select 2) select 1;

            if (
                _oldEffectiveBlood >= ACM_REVERSIBLE_CA_BLOODVOLUME &&
                {_newEffectiveBlood < ACM_REVERSIBLE_CA_BLOODVOLUME}
            ) then {
                _events pushBack [
                    _now,
                    format [
                        "Effective blood volume below %1 L (ACM reversible cardiac-arrest threshold)",
                        (round (ACM_REVERSIBLE_CA_BLOODVOLUME * 10)) / 10
                    ]
                ];
            };

            if (
                _oldEffectiveBlood >= ACM_CA_BLOODVOLUME &&
                {_newEffectiveBlood < ACM_CA_BLOODVOLUME}
            ) then {
                _events pushBack [
                    _now,
                    format [
                        "Effective blood volume below %1 L (ACM cardiac-arrest threshold)",
                        (round (ACM_CA_BLOODVOLUME * 10)) / 10
                    ]
                ];
            };

            if (
                _oldEffectiveBlood >= ACM_ASYSTOLE_BLOODVOLUME &&
                {_newEffectiveBlood < ACM_ASYSTOLE_BLOODVOLUME}
            ) then {
                _events pushBack [
                    _now,
                    format [
                        "Effective blood volume below %1 L (ACM asystole threshold)",
                        (round (ACM_ASYSTOLE_BLOODVOLUME * 10)) / 10
                    ]
                ];
            };
        };

        // Remember current states for the next iteration.
        _previousStates = _statePairs;

        // Keep only the most recent eight events.
        while {
            count _events > 8
        } do {
            _events deleteAt 0;
        };

        // Generate the formatted report.
        private _report = [
            _target,
            _numericPairs,
            _statePairs,
            _history,
            _events,
            _startedAt
        ] call FUNC(monitor_renderReport);

        // Update the Zeus overlay.
        if (!isNull _reportControl) then {
            if (_report isEqualType "") then {
                _reportControl ctrlSetStructuredText parseText _report;
            } else {
                _reportControl ctrlSetStructuredText _report;
            };

            _reportControl ctrlCommit 0;
        };

        uiSleep 1;
    };

    // Clean up only if this is still the active report.
    if (
        (uiNamespace getVariable [
            QGVAR(monitor_reportGeneration),
            -1
        ]) isEqualTo _generation
    ) then {
        if (!isNull _reportControl) then {
            _reportControl ctrlSetStructuredText parseText "";
            _reportControl ctrlShow false;
        };

        uiNamespace setVariable [
            QGVAR(monitor_reportControl),
            controlNull
        ];
    };
};
