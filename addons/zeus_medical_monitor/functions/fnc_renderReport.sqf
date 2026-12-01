#include "..\script_component.hpp"

/*
    Arguments:
    [
        unit,
        numericPairs,
        statePairs,
        history,
        events,
        startedAt
    ]

    Returns:
    Structured Text
*/

params [
    "_unit",
    "_numericPairs",
    "_statePairs",
    "_history",
    "_events",
    "_startedAt"
];

private _lines = [];

// Colors.
private _white = "#FFFFFF";
private _muted = "#A0A8B5";
private _normal = "#9FE3B3";
private _warning = "#FFD166";
private _danger = "#FF7676";
private _accent = "#9CDCFE";

// --------------------------------------------------
// Helper: Append a line with a real structured-text
// line break.
// --------------------------------------------------

private _addLine = {
    params ["_line"];

    if !(_lines isEqualTo []) then {
        _lines pushBack lineBreak;
    };

    _lines pushBack _line;
};

// --------------------------------------------------
// HEADER
// --------------------------------------------------

private _header = composeText [
    (text "ACM MEDICAL MONITOR") setAttributes [
        "color", _white,
        "size", "1.1",
        "font", "RobotoCondensedBold"
    ]
];

[_header] call _addLine;

private _patientStatus = if (alive _unit) then {
    "ALIVE"
} else {
    "DECEASED"
};

private _unitType = if (isPlayer _unit) then {
    "PLAYER"
} else {
    "AI"
};

private _unitInfo = composeText [
    (text _patientStatus) setAttributes [
        "color", if (alive _unit) then {_normal} else {_danger},
        "size", "0.8"
    ],
    text "  |  ",
    (text _unitType) setAttributes [
        "color", _muted,
        "size", "0.8"
    ],
    text "  |  ",
    (text (groupId (group _unit))) setAttributes [
        "color", _muted,
        "size", "0.8"
    ]
];

[_unitInfo] call _addLine;

// --------------------------------------------------
// PHYSIOLOGICAL VALUES
// --------------------------------------------------

[_lines] call {
    params ["_unused"];
};

[_lines] call {
    params ["_unused"];
};

[(
    text "PHYSIOLOGICAL PARAMETERS"
) setAttributes [
    "color", _accent,
    "size", "0.9",
    "font", "RobotoCondensedBold"
]] call _addLine;

{
    _x params [
        "_label",
        "_value",
        "_unitLabel",
        "_precision",
        "_deadBand"
    ];

    private _valueText = "N/A";
    private _validValue = (
        _value isEqualType 0 &&
        {_value >= 0}
    );

    if (_validValue) then {
        private _factor = 10 ^ _precision;
        private _roundedValue = round (_value * _factor) / _factor;

        _valueText = format [
            "%1 %2",
            _roundedValue,
            _unitLabel
        ];
    };

    // Calculate trend. Sample index 0 is the timestamp.
    private _trend = [
        _history,
        _forEachIndex + 1,
        _deadBand,
        _unitLabel
    ] call FUNC(formatTrend);

    // Suppress uninteresting zero values.
    private _suppressNormalZero = (
        _label in [
            "Internal bleeding rate",
            "Hemothorax bleeding rate",
            "Capillary-damage bleeding rate",
            "Airway inflammation",
            "Lung tissue damage",
            "Capillary damage",
            "Vasoconstriction",
            "Hemothorax fluid",
            "CS buildup",
            "Chlorine buildup",
            "Sarin buildup",
            "Lewisite buildup"
        ] &&
        {_validValue} &&
        {_value <= 0}
    );

    if (
        !_suppressNormalZero &&
        {!(_label isEqualTo "CBRN breathing ability" && {_validValue} && {_value >= 100})}
    ) then {

        private _labelText = (text _label) setAttributes [
            "color", _muted,
            "size", "0.78"
        ];

        private _valueTextFormatted = (text _valueText) setAttributes [
            "color", if (_validValue) then {_white} else {_muted},
            "size", "0.78"
        ];

        private _numericLine = composeText [
            _labelText,
            text ": ",
            _valueTextFormatted,
            text "  ",
            _trend
        ];

        [_numericLine] call _addLine;
    };

} forEach _numericPairs;

// --------------------------------------------------
// MEDICAL STATES
// --------------------------------------------------

[(
    text "MEDICAL STATES"
) setAttributes [
    "color", _accent,
    "size", "0.9",
    "font", "RobotoCondensedBold"
]] call _addLine;

private _activeStateCount = 0;

{
    _x params [
        "_label",
        "_value"
    ];

    private _alwaysShow = _label in [
        "Patient",
        "Consciousness",
        "Pulse",
        "Cardiac rhythm"
    ];

    private _isNormal = _value in [
        "NONE",
        "NO",
        "INACTIVE",
        "NOT APPLICABLE (CONSCIOUS)"
    ];

    switch (_label) do {
        case "Patient": {
            _isNormal = _value isEqualTo "ALIVE";
        };

        case "Consciousness": {
            _isNormal = _value isEqualTo "CONSCIOUS";
        };

        case "Pulse": {
            _isNormal = _value isEqualTo "PRESENT";
        };

        case "Cardiac rhythm": {
            _isNormal = _value isEqualTo "SINUS";
        };

        case "Airway reflex": {
            _isNormal = _value in [
                "PRESENT",
                "NOT APPLICABLE (CONSCIOUS)"
            ];
        };
    };

    if (_alwaysShow || {!_isNormal}) then {

        private _stateColor = if (_isNormal) then {
            _normal
        } else {
            _danger
        };

        private _stateFont = if (_isNormal) then {
            "RobotoCondensed"
        } else {
            "RobotoCondensedBold"
        };

        private _stateLine = composeText [
            (text _label) setAttributes [
                "color", _muted,
                "size", "0.78",
                "font", "RobotoCondensed"
            ],
            text ": ",
            (text _value) setAttributes [
                "color", _stateColor,
                "size", "0.78",
                "font", _stateFont
            ]
        ];

        [_stateLine] call _addLine;
            };

    if (!_isNormal) then {
        _activeStateCount = _activeStateCount + 1;
    };

} forEach _statePairs;

if (_activeStateCount isEqualTo 0) then {
    [(
        text "No additional active medical complications."
    ) setAttributes [
        "color", _normal,
        "size", "0.78"
    ]] call _addLine;
};

// --------------------------------------------------
// RECENT MEDICAL EVENTS (NEWEST FIRST)
// --------------------------------------------------

[
    (text "RECENT CHANGES") setAttributes [
        "color", _accent,
        "size", "0.9",
        "font", "RobotoCondensedBold"
    ]
] call _addLine;

if (_events isEqualTo []) then {

    [
        (text "No state/threshold changes recorded yet.") setAttributes [
            "color", _muted,
            "size", "0.78",
            "font", "RobotoCondensed"
        ]
    ] call _addLine;

} else {

    // Iterate backwards: newest event first.
    for "_i" from ((count _events) - 1) to 0 step -1 do {

        private _event = _events select _i;

        _event params [
            "_time",
            "_message"
        ];

        private _elapsed = floor (_time - _startedAt);
        private _minutes = floor (_elapsed / 60);
        private _seconds = _elapsed mod 60;

        private _secondText = if (_seconds < 10) then {
            format ["0%1", _seconds]
        } else {
            str _seconds
        };

        private _eventLine = composeText [
            (text (format [
                "T+%1:%2",
                _minutes,
                _secondText
            ])) setAttributes [
                "color", _warning,
                "size", "0.75",
                "font", "RobotoCondensed"
            ],

            text "   ",

            (text _message) setAttributes [
                "color", _white,
                "size", "0.75",
                "font", "RobotoCondensed"
            ]
        ];

        [_eventLine] call _addLine;
    };
};

// --------------------------------------------------
// RETURN STRUCTURED TEXT
// --------------------------------------------------

composeText _lines
